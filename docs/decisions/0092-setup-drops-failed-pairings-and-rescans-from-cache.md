# 0092 — Setup drops failed pairings at once and rescans from the cache

Date: 2026-11-29
Status: accepted (user, 2026-11-29: both changes approved after the iOS app's
on-phone rounds).
Amends [0087](0087-ios-setup-app-over-ble.md)'s scanning rule ("answers
`Scan` from that cache when it is < 120 s old") and
[0091](0091-setup-idle-counts-requests-not-links.md)'s consequence that a
mistyped passkey leaves 60 s to retry on the same link. Protocol, GATT table
and wire formats are unchanged.

## Decision
- **A failed pairing drops the link.** On trouble-host's
  `GattConnectionEvent::PairingFailed` (the phone's Cancel, which iOS sends as
  SMP Pairing Failed; a wrong passkey; an SMP timeout) the device logs
  `SETUP pairing_failed …; disconnecting`, waits 200 ms so a locally queued
  SMP Pairing Failed is sent, disconnects and advertises again. A retry is a
  new connection with a new passkey. 0091's 60 s unpaired-link timeout stays
  for a phone that never answers.
- **A connected phone's `Scan` is answered from the last good scan, whatever
  its age** (`setup_policy::scan_source`). The radio sweeps under a live link
  only when the device has no successful scan yet, the only way to answer.
  Between connections the device still rescans every 60 s (`RESCAN_S`).

## Why
iOS does not tell the app that Cancel was tapped; the app only learns of it
when the link drops, which took up to 60 s, with the app stuck on
"Connecting". iOS also does not retry pairing on the same link, so holding
it bought nothing.

A sweep under a live link takes the shared radio for seconds. After 0087's
120 s cache age, the app's "Scan again" swept and could drop the phone's
link (seen on the user's iPhone 2026-11-29: the form was left dead). The
list is at most ~60 s old when a phone connects. Rejected: one fresh sweep
per session (the sweep is the failure), and asking the app to reconnect for
a fresh list (slower than typing the name).

## Consequences
- A network that appears while a phone is connected is not listed until the
  phone reconnects; the app's "Other network" entry joins it by name.
- "Scan again" in the app returns at once with the same list during a
  session. A failed scan is still retried by the next `Scan`.
- Verified on the board 2026-11-30 (`ccbf1d2`, USB-flashed as build 16
  `0.1.16-setup`) with the user's iPhone: Cancel on the passkey prompt
  returns the app to its list within a second or two; "Scan again" more
  than 2 min after connecting keeps the link.
