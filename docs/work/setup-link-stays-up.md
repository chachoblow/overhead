# Setup drops failed pairings at once and rescans without the radio
Status: blocked: user flashes or releases the image, then tests Cancel and Scan again on the iPhone
Started: 2026-11-29. Scope: PLAN M7 (gift readiness, setup app polish); decisions [0087](../decisions/0087-ios-setup-app-over-ble.md), [0091](../decisions/0091-setup-idle-counts-requests-not-links.md)

## Outcome
In the BLE setup window (`firmware/src/setup_mode.rs`):
1. When pairing fails (iPhone Cancel, wrong passkey, SMP timeout), the device
   drops the link at once and advertises again, instead of holding the
   unpaired link until 0091's 60 s timeout. The app returns to its list.
2. A `Scan` from a connected phone is answered from the last good scan,
   whatever its age; the radio sweeps under a live link only when no good
   list exists (today's behaviour in that case).

## Done when
- Host tests cover the scan-source rule (`setup_policy`).
- `cargo check --workspace`, `cargo test --workspace`, firmware host tests
  (`--features device`) and the device build pass.
- A decision records both rules (amends 0087's scan cache and 0091's
  "60 s to retry a mistyped passkey").
- User, on the phone (after a release or USB flash): Cancel on the passkey
  prompt returns to the list within a second or two; Scan again more than
  2 min after connecting keeps the link.

## Boundaries
No wire-format change; no OTA release, no push. Toolchain unchanged.

## Human gates
- Phone test of both behaviours: needs a flashed or released image; asked at completion.

## Plan
- [x] `setup_policy::scan_source` + tests; drop `SCAN_CACHE_S`.
- [x] `setup_mode`: disconnect on `GattConnectionEvent::PairingFailed`; use `scan_source` in `Request::Scan`.
- [x] Decision 0092; 0087 note; firmware README; HANDOFF.
- [x] Checks and device build; commit.
- [ ] User: USB flash (`mac.sh flash`, an `OTA_CHANNEL=beta` build) or release 17, then the phone test in Done when.
- [ ] On a pass: promote (PROGRESS, HANDOFF), delete this file.

## Discoveries and assumptions
- trouble-host 0.7.0 (pinned): a peer SMP Pairing Failed (iOS Cancel sends
  Passkey Entry Failed) and local failures (confirm mismatch, SMP timeout)
  all surface as `GattConnectionEvent::PairingFailed(Error)`
  (`security_manager/pairing/peripheral.rs` `enter` → `Self::Error`). For a
  local failure the SMP Pairing Failed PDU is queued first; the device waits
  200 ms before `conn.raw().disconnect()` so it is sent.
- Scan freshness: the advertising loop already rescans every `RESCAN_S` (60 s)
  while no phone is connected, so a new connection sees a list at most ~60 s
  old. A network that appears mid-session is not listed until the phone
  reconnects; the app's "Other network" field covers it. Rejected: one fresh
  scan per session (the sweep is what drops the link), and scanning after a
  disconnect only (the loop already does).

## Verification
2026-11-29, Mac: `cargo check --workspace` ok; `cargo test --workspace` 346
passed; firmware host tests default 40, `--features device` 181 passed;
`OTA_CHANNEL=beta cargo build --release --locked --bin overhead-s3-device
--features device` ok (2,113,568 B, 67.19 % of the slot), `image_gate.py`
exit 0. Not flashed: both behaviours need the iPhone.

## Open questions
