//! 0087 setup-window rules, host-tested: the boot-hold gesture, when the
//! window opens, the scan list sent to the app, how a `Configure` becomes
//! settings (0084), and when setup gives up and runs on what is stored. The
//! target side (`setup_mode`) owns the radio, BLE and panel.
use crate::settings_store::{Settings, Site, Wifi};
use overhead_setup::{Configure, ConfigureResult, Security, SetupReason, TestWifi};

/// Held this long at boot: setup.
pub const SETUP_HOLD_MS: u64 = 3_000;
/// Held this long: factory reset.
pub const RESET_HOLD_MS: u64 = 10_000;
/// The stored network must join within this long after boot, or the device
/// restarts into setup.
pub const JOIN_TIMEOUT_S: u64 = 5 * 60;
/// With settings stored, setup with no app connected for this long restarts
/// into the normal run (a router slower than the device after a power cut
/// must not strand it in setup).
pub const SETUP_IDLE_S: u64 = 10 * 60;
/// A link that has not paired this long after connecting, or after its last
/// passkey was shown, is dropped (0091).
pub const PAIR_TIMEOUT_S: u64 = 60;

/// What ends a setup session early (0091).
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Expiry {
    /// Drop the link: it has not paired in time.
    Disconnect,
    /// Restart on the stored settings: no request answered for
    /// [`SETUP_IDLE_S`].
    Restart,
}

/// The window's idle clock (0091): time since the window opened or a request
/// was last answered. A link, connected or dropped, does not reset it, so a
/// phone that holds or repeats a link without asking anything cannot keep a
/// configured device in setup. A request being handled is not idle: the
/// caller answers it before the clock is checked again.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct Idle {
    configured: bool,
    since_s: u64,
}

impl Idle {
    /// `configured`: settings are stored, so idling ends the window.
    pub const fn new(configured: bool, now_s: u64) -> Self {
        Self {
            configured,
            since_s: now_s,
        }
    }

    /// A request was answered at `now_s`.
    pub fn answered(&mut self, now_s: u64) {
        self.since_s = self.since_s.max(now_s);
    }

    /// Seconds from `now_s` until the window restarts (0 once due); `None`
    /// without stored settings, where setup waits for as long as it takes.
    pub fn restart_in_s(&self, now_s: u64) -> Option<u64> {
        self.configured.then(|| {
            self.since_s
                .saturating_add(SETUP_IDLE_S)
                .saturating_sub(now_s)
        })
    }

    /// Within a session: the next expiry and the seconds from `now_s` until
    /// it (0 once due). `pairing_since_s` is when the link connected or last
    /// showed a passkey; `None` once paired.
    pub fn session_expiry(
        &self,
        now_s: u64,
        pairing_since_s: Option<u64>,
    ) -> Option<(u64, Expiry)> {
        let pair = pairing_since_s.map(|t| {
            (
                t.saturating_add(PAIR_TIMEOUT_S).saturating_sub(now_s),
                Expiry::Disconnect,
            )
        });
        let restart = self.restart_in_s(now_s).map(|s| (s, Expiry::Restart));
        match (pair, restart) {
            // The restart wins a tie: it ends the link too.
            (Some(p), Some(r)) => Some(if p.0 < r.0 { p } else { r }),
            (p, r) => p.or(r),
        }
    }
}

/// Networks sent per scan, strongest first.
pub const SCAN_MAX: usize = 20;
/// While no app is connected the device rescans this often, so a `Scan` is
/// answered without sweeping channels under a live BLE link (a sweep can
/// outlast a central's supervision timeout).
pub const RESCAN_S: u64 = 60;

/// Where a connected phone's `Scan` is answered from (0092).
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum ScanSource {
    /// The last good scan, whatever its age: a sweep under a live link takes
    /// the shared radio long enough to drop it, and the device rescans every
    /// [`RESCAN_S`] between connections anyway.
    Cached,
    /// No good list yet: sweep once, as the only way to answer.
    Radio,
}

/// `cached_ok`: the last scan succeeded (an empty list from a working scan
/// still counts); `None` if the device has not scanned yet.
pub fn scan_source(cached_ok: Option<bool>) -> ScanSource {
    match cached_ok {
        Some(true) => ScanSource::Cached,
        Some(false) | None => ScanSource::Radio,
    }
}

/// What the knob switch held at boot asks for.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum BootHold {
    None,
    Setup,
    FactoryReset,
}

pub fn classify_hold(held_ms: u64) -> BootHold {
    match held_ms {
        ms if ms >= RESET_HOLD_MS => BootHold::FactoryReset,
        ms if ms >= SETUP_HOLD_MS => BootHold::Setup,
        _ => BootHold::None,
    }
}

/// Whether to open the setup window, and why. `join_timed_out`: the previous
/// boot gave up joining (a flag kept across the reset). On probation (0086)
/// the gestures and the join flag wait: the health check decides first, and
/// a stored record always exists there.
pub fn setup_reason(
    settings: &Settings,
    hold: BootHold,
    join_timed_out: bool,
    on_probation: bool,
) -> Option<SetupReason> {
    if settings.wifi.is_none() || settings.site.is_none() {
        return Some(SetupReason::Unconfigured);
    }
    if on_probation {
        return None;
    }
    match hold {
        BootHold::FactoryReset => Some(SetupReason::FactoryReset),
        BootHold::Setup => Some(SetupReason::Button),
        BootHold::None if join_timed_out => Some(SetupReason::JoinTimeout),
        BootHold::None => None,
    }
}

/// What a factory reset keeps: nothing personal. The channel returns to
/// `stable`; the failed build is kept so a known-bad image is not offered
/// again.
pub fn factory_reset(s: &Settings) -> Settings {
    Settings {
        failed_build: s.failed_build,
        ..Settings::defaults(overhead_update::Channel::Stable)
    }
}

/// Checks a `Configure` with the settings record's own rules and returns
/// the network and site to test.
pub fn accept(c: &Configure) -> Result<(Wifi, Site), ConfigureResult> {
    c.check()?;
    let wifi = Wifi::new(c.ssid, c.passphrase).ok_or(ConfigureResult::InvalidPassphrase)?;
    let site = Site {
        lat_deg: c.lat_deg,
        lon_deg: c.lon_deg,
        alt_m: c.alt_m,
    };
    if !site.valid() {
        return Err(ConfigureResult::InvalidSite);
    }
    Ok((wifi, site))
}

/// Checks a `TestWifi` like a `Configure`'s network.
pub fn accept_test(t: &TestWifi) -> Result<Wifi, ConfigureResult> {
    t.check()?;
    Wifi::new(t.ssid, t.passphrase).ok_or(ConfigureResult::InvalidPassphrase)
}

/// A test join's result as `TestWifi` reports it: the join's `Saved` (it
/// worked) is `Joined`, as nothing is stored.
pub fn test_only(join: ConfigureResult) -> ConfigureResult {
    match join {
        ConfigureResult::Saved => ConfigureResult::Joined,
        r => r,
    }
}

/// The record to save after a successful test: the new network and site,
/// everything else (channel, failed/pending build) kept.
pub fn configured(s: &Settings, wifi: Wifi, site: Site) -> Settings {
    Settings {
        wifi: Some(wifi),
        site: Some(site),
        ..*s
    }
}

/// Up to `SCAN_MAX` networks, one entry per SSID (its strongest access
/// point and that point's channel), strongest first; hidden (empty) SSIDs
/// are left out.
#[derive(Clone)]
pub struct NetworkList {
    /// SSID, RSSI (dBm), security, channel.
    entries: [(Ssid, i8, Security, u8); SCAN_MAX],
    len: usize,
}

#[derive(Clone, Copy)]
struct Ssid {
    bytes: [u8; overhead_setup::SSID_MAX],
    len: u8,
}

impl Ssid {
    fn as_str(&self) -> &str {
        core::str::from_utf8(&self.bytes[..usize::from(self.len)]).unwrap_or("")
    }
}

impl Default for NetworkList {
    fn default() -> Self {
        Self::new()
    }
}

impl NetworkList {
    pub const fn new() -> Self {
        Self {
            entries: [(
                Ssid {
                    bytes: [0; overhead_setup::SSID_MAX],
                    len: 0,
                },
                0,
                Security::Unsupported,
                0,
            ); SCAN_MAX],
            len: 0,
        }
    }

    /// The channel of `ssid`'s strongest access point, if it was seen.
    pub fn channel_of(&self, ssid: &str) -> Option<u8> {
        self.entries[..self.len]
            .iter()
            .find(|e| e.0.as_str() == ssid)
            .map(|e| e.3)
            .filter(|c| (1..=14).contains(c))
    }

    pub fn offer(&mut self, ssid: &str, rssi_dbm: i8, security: Security, channel: u8) {
        let b = ssid.as_bytes();
        if b.is_empty() || b.len() > overhead_setup::SSID_MAX || b.iter().all(|c| *c == 0) {
            return;
        }
        if let Some(e) = self.entries[..self.len]
            .iter_mut()
            .find(|e| e.0.as_str() == ssid)
        {
            if rssi_dbm > e.1 {
                e.1 = rssi_dbm;
                e.2 = security;
                e.3 = channel;
            }
            return;
        }
        let mut s = Ssid {
            bytes: [0; overhead_setup::SSID_MAX],
            len: b.len() as u8,
        };
        s.bytes[..b.len()].copy_from_slice(b);
        if self.len < SCAN_MAX {
            self.entries[self.len] = (s, rssi_dbm, security, channel);
            self.len += 1;
        } else if let Some(weakest) = self.entries.iter_mut().min_by_key(|e| e.1)
            && rssi_dbm > weakest.1
        {
            *weakest = (s, rssi_dbm, security, channel);
        }
    }

    /// Strongest first (ties keep scan order).
    pub fn sorted(&mut self) -> impl Iterator<Item = overhead_setup::Network<'_>> {
        let entries = &mut self.entries[..self.len];
        // Insertion sort: at most 20 entries, no allocation.
        for i in 1..entries.len() {
            let mut j = i;
            while j > 0 && entries[j - 1].1 < entries[j].1 {
                entries.swap(j - 1, j);
                j -= 1;
            }
        }
        entries
            .iter()
            .map(|(s, rssi, sec, _)| overhead_setup::Network {
                rssi_dbm: *rssi,
                security: *sec,
                ssid: s.as_str(),
            })
    }

    pub fn len(&self) -> usize {
        self.len
    }

    pub fn is_empty(&self) -> bool {
        self.len == 0
    }
}

/// The advertised name, `OVERHEAD-` and the last two MAC bytes in hex.
pub fn ble_name(mac: [u8; 6]) -> [u8; 13] {
    const HEX: &[u8; 16] = b"0123456789ABCDEF";
    let mut name = *b"OVERHEAD-0000";
    for (i, b) in [mac[4], mac[5]].iter().enumerate() {
        name[9 + 2 * i] = HEX[usize::from(b >> 4)];
        name[10 + 2 * i] = HEX[usize::from(b & 0xf)];
    }
    name
}

/// Short phrase for the Sharp after a failed test.
pub fn failure_phrase(r: ConfigureResult) -> &'static str {
    match r {
        ConfigureResult::Saved => "saved",
        ConfigureResult::InvalidSsid => "name not valid",
        ConfigureResult::InvalidPassphrase => "password not valid",
        ConfigureResult::InvalidSite => "location not valid",
        ConfigureResult::NetworkNotFound => "network not found",
        ConfigureResult::WrongPassphrase => "wrong password",
        ConfigureResult::NoAddress => "no address from the router",
        ConfigureResult::JoinFailed => "could not join",
        ConfigureResult::SaveFailed => "could not save",
        ConfigureResult::Joined => "joined",
    }
}

/// The reset-surviving flag `setup_mode` keeps in RTC memory: a magic word
/// so power-on garbage never reads as a request.
pub const JOIN_TIMEOUT_FLAG: u32 = 0x4F48_4A54; // "OHJT"

#[cfg(test)]
mod tests {
    extern crate std;
    use super::*;
    use overhead_update::Channel;

    #[test]
    fn scan_uses_the_last_good_list_whatever_its_age() {
        assert_eq!(scan_source(Some(true)), ScanSource::Cached);
    }

    #[test]
    fn scan_sweeps_only_without_a_good_list() {
        assert_eq!(scan_source(None), ScanSource::Radio);
        assert_eq!(scan_source(Some(false)), ScanSource::Radio);
    }

    fn stored() -> Settings {
        Settings {
            channel: Channel::Beta,
            failed_build: Some(9),
            pending_build: None,
            wifi: Wifi::new("home", "password1"),
            site: Some(Site {
                lat_deg: 51.5,
                lon_deg: -0.1,
                alt_m: 20.0,
            }),
        }
    }

    #[test]
    fn an_unconfigured_window_never_restarts() {
        let idle = Idle::new(false, 0);
        assert_eq!(idle.restart_in_s(10 * SETUP_IDLE_S), None);
        assert_eq!(idle.session_expiry(0, None), None);
        // An unpaired link is still dropped.
        assert_eq!(
            idle.session_expiry(30, Some(0)),
            Some((30, Expiry::Disconnect))
        );
    }

    #[test]
    fn only_answered_requests_reset_the_idle_clock() {
        let mut idle = Idle::new(true, 100);
        assert_eq!(idle.restart_in_s(100), Some(SETUP_IDLE_S));
        assert_eq!(idle.restart_in_s(100 + SETUP_IDLE_S), Some(0));
        assert_eq!(idle.restart_in_s(u64::MAX), Some(0));
        idle.answered(400);
        assert_eq!(idle.restart_in_s(400), Some(SETUP_IDLE_S));
        // An earlier time never moves it back.
        idle.answered(200);
        assert_eq!(idle.restart_in_s(400), Some(SETUP_IDLE_S));
    }

    #[test]
    fn a_link_held_without_requests_restarts_a_configured_window() {
        // Paired at once, then silent: the restart still comes.
        let idle = Idle::new(true, 0);
        assert_eq!(
            idle.session_expiry(SETUP_IDLE_S - 5, None),
            Some((5, Expiry::Restart))
        );
        // Unpaired links are dropped first, and dropping them does not
        // reset the clock: repeated links end at the same restart.
        for connected in [0, 100, SETUP_IDLE_S - 30] {
            let (wait, why) = idle.session_expiry(connected, Some(connected)).unwrap();
            if connected + PAIR_TIMEOUT_S < SETUP_IDLE_S {
                assert_eq!((wait, why), (PAIR_TIMEOUT_S, Expiry::Disconnect));
            } else {
                assert_eq!((wait, why), (30, Expiry::Restart));
            }
        }
        // A tie goes to the restart.
        let tie = SETUP_IDLE_S - PAIR_TIMEOUT_S;
        assert_eq!(
            idle.session_expiry(tie, Some(tie)),
            Some((PAIR_TIMEOUT_S, Expiry::Restart))
        );
    }

    #[test]
    fn a_new_passkey_restarts_the_pairing_time() {
        let idle = Idle::new(false, 0);
        assert_eq!(
            idle.session_expiry(50, Some(40)),
            Some((50, Expiry::Disconnect))
        );
        assert_eq!(
            idle.session_expiry(200, Some(0)),
            Some((0, Expiry::Disconnect))
        );
    }

    #[test]
    fn holds_classify_at_the_thresholds() {
        assert_eq!(classify_hold(0), BootHold::None);
        assert_eq!(classify_hold(2_999), BootHold::None);
        assert_eq!(classify_hold(3_000), BootHold::Setup);
        assert_eq!(classify_hold(9_999), BootHold::Setup);
        assert_eq!(classify_hold(10_000), BootHold::FactoryReset);
        assert_eq!(classify_hold(60_000), BootHold::FactoryReset);
    }

    #[test]
    fn the_window_opens_for_each_reason() {
        let s = stored();
        let empty = Settings::defaults(Channel::Stable);
        let no_site = Settings { site: None, ..s };
        use SetupReason::*;
        assert_eq!(
            setup_reason(&empty, BootHold::None, false, false),
            Some(Unconfigured)
        );
        assert_eq!(
            setup_reason(&no_site, BootHold::None, false, false),
            Some(Unconfigured)
        );
        assert_eq!(setup_reason(&s, BootHold::None, false, false), None);
        assert_eq!(
            setup_reason(&s, BootHold::Setup, false, false),
            Some(Button)
        );
        assert_eq!(
            setup_reason(&s, BootHold::FactoryReset, true, false),
            Some(FactoryReset)
        );
        assert_eq!(
            setup_reason(&s, BootHold::None, true, false),
            Some(JoinTimeout)
        );
        // Probation: only a missing record opens it.
        assert_eq!(setup_reason(&s, BootHold::Setup, true, true), None);
        assert_eq!(setup_reason(&s, BootHold::FactoryReset, false, true), None);
        assert_eq!(
            setup_reason(&empty, BootHold::None, false, true),
            Some(Unconfigured)
        );
    }

    #[test]
    fn factory_reset_keeps_only_the_failed_build() {
        let r = factory_reset(&stored());
        assert_eq!(r.wifi, None);
        assert_eq!(r.site, None);
        assert_eq!(r.channel, Channel::Stable);
        assert_eq!(r.failed_build, Some(9));
        assert_eq!(r.pending_build, None);
    }

    #[test]
    fn configure_is_checked_and_keeps_other_settings() {
        let c = Configure {
            ssid: "new",
            passphrase: "correct horse",
            lat_deg: 40.0,
            lon_deg: -74.0,
            alt_m: 10.0,
        };
        let (wifi, site) = accept(&c).unwrap();
        let s = configured(&stored(), wifi, site);
        assert_eq!(s.wifi.unwrap().ssid(), "new");
        assert_eq!(s.wifi.unwrap().passphrase(), "correct horse");
        assert_eq!(s.site.unwrap().lat_deg, 40.0);
        assert_eq!(s.channel, Channel::Beta);
        assert_eq!(s.failed_build, Some(9));
        // The protocol's rules and the record's agree.
        for (ssid, pass, lat, want) in [
            ("", "password1", 0.0, ConfigureResult::InvalidSsid),
            ("x", "short", 0.0, ConfigureResult::InvalidPassphrase),
            ("x", "password1", 91.0, ConfigureResult::InvalidSite),
        ] {
            let c = Configure {
                ssid,
                passphrase: pass,
                lat_deg: lat,
                ..c
            };
            assert_eq!(accept(&c).map(|_| ()), Err(want));
        }
    }

    #[test]
    fn test_wifi_is_checked_and_never_reports_saved() {
        let ok = TestWifi {
            ssid: "new",
            passphrase: "correct horse",
        };
        assert_eq!(accept_test(&ok).unwrap().ssid(), "new");
        let short = TestWifi {
            passphrase: "short",
            ..ok
        };
        assert_eq!(
            accept_test(&short).map(|_| ()),
            Err(ConfigureResult::InvalidPassphrase)
        );
        assert_eq!(test_only(ConfigureResult::Saved), ConfigureResult::Joined);
        assert_eq!(
            test_only(ConfigureResult::WrongPassphrase),
            ConfigureResult::WrongPassphrase
        );
    }

    #[test]
    fn scan_list_dedupes_sorts_and_caps() {
        let mut l = NetworkList::new();
        l.offer("", -30, Security::Open, 1);
        l.offer("\0\0", -30, Security::Open, 1);
        l.offer("b", -70, Security::Personal, 1);
        l.offer("a", -50, Security::Personal, 6);
        l.offer("b", -40, Security::Unsupported, 11); // stronger AP of the same SSID
        l.offer("a", -90, Security::Open, 3); // weaker: ignored
        assert_eq!(l.channel_of("a"), Some(6));
        assert_eq!(l.channel_of("b"), Some(11));
        assert_eq!(l.channel_of("c"), None);
        let got: std::vec::Vec<_> = l
            .sorted()
            .map(|n| (n.ssid, n.rssi_dbm, n.security))
            .collect();
        assert_eq!(
            got,
            [
                ("b", -40, Security::Unsupported),
                ("a", -50, Security::Personal)
            ]
        );

        let mut l = NetworkList::new();
        for i in 0..30i8 {
            let name = std::format!("n{i}");
            l.offer(&name, -100 + i, Security::Personal, 0);
        }
        assert_eq!(l.len(), SCAN_MAX);
        let got: std::vec::Vec<_> = l.sorted().map(|n| n.rssi_dbm).collect();
        assert_eq!(got.first(), Some(&-71));
        assert_eq!(got.last(), Some(&-90));
        assert!(got.windows(2).all(|w| w[0] >= w[1]));
    }

    #[test]
    fn names_and_phrases() {
        assert_eq!(
            &ble_name([0x80, 0x45, 0x6b, 0x2a, 0x45, 0x08]),
            b"OVERHEAD-4508"
        );
        assert_eq!(
            failure_phrase(ConfigureResult::WrongPassphrase),
            "wrong password"
        );
    }
}
