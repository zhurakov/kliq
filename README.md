# Kliq — local Input Monitoring edition

Based on [Crafter Station/Kliq](https://github.com/crafter-station/kliq), upstream commit `82409b253ab090d150d5d4bcb401ff300a36edba`.
Original design and implementation © 2026 Crafter Station; sound design by Cris. MIT licensed (see LICENSE).

Native Swift, SwiftUI and AppKit menu bar app. No third-party dependencies or network requests.
The original seven sound profiles, keyboard press/release sounds, modifiers, repeat filtering,
mouse and trackpad click sounds, output selection, hotkey, tone controls and sleep triggers remain.
Trackpad gestures/scroll sounds were not present upstream and are not added.

## Permissions and privacy

- Only **Input Monitoring** is needed for global keyboard/click sounds. Click **Allow Access** in the welcome window.
- Uses `CGPreflightListenEventAccess()` / `CGRequestListenEventAccess()` and a passive `.listenOnly` session `CGEventTap`.
- No Accessibility permission, Full Disk Access, System & App Protection Override, Apple Events, microphone/camera capture or screen capture.
- Notifications and launch at login are optional, user-enabled features.
- No text decoding, input recording, event history, counters, profile usage analytics or telemetry. The Stats page explains this policy.
- Key codes are transiently mapped to bundled sounds; only app preferences, including the user-configured shortcut, are saved locally.
- No quarantine removal, TCC editing/reset, private translocation API, or security bypass.
- Secure Input/password fields may suppress events. Kliq respects this and does not attempt a fallback.
- If macOS refuses the passive tap, Kliq shows an error and does not request broader access.

## Build and run

Requires Xcode / Swift with macOS SDK 15 or later. Validated on Apple Silicon, macOS 27.3 (26C5047e), using Swift 6.4.2 and SDK 27.2.

```sh
BUILD_SYSTEM=native CODESIGN_IDENTITY=- ./build.sh
open build/Kliq.app
```

The installed beta toolchain stalled in the default `swiftbuild` SDK stat cache.
`BUILD_SYSTEM=native` selects the still-supported (deprecated) SwiftPM engine to avoid that toolchain issue; the app runtime is unchanged.
The default remains `swiftbuild` for newer toolchains.

Default builds are **arm64**. `UNIVERSAL=1` explicitly adds Intel support.
`./script/build_and_run.sh --verify` builds, launches the bundle and checks the process.
The local build uses ad-hoc signing with hardened runtime and an empty entitlements dictionary;
it is not Developer ID notarized. Do not disable Gatekeeper or other protections.
Rebuilds may require re-enabling Input Monitoring because the code signature changes.
Use a stable signing identity via `CODESIGN_IDENTITY` if you have one.

## Architecture

- `App/`: lifecycle, observable state and preferences, subsystem wiring.
- `Input/`: Input Monitoring permission lifecycle and a passive tap on a dedicated thread.
- `Audio/`: 24-voice AVAudioEngine, key-to-sample mapping, bundled sound discovery.
- `Sleep/`: local CoreAudio/CoreMediaIO activity flags, Music/Spotify playback notifications. No audio/video acquisition or automation.
- `System/`: Carbon shortcut, output routing, optional login item and notifications.
- `UI/`: original SwiftUI settings/onboarding and AppKit status menu.
- `Stats/`: inert placeholder only; there is no event analytics pipeline.

`python3 script/audit_privacy.py` checks the privacy boundary, license and sound integrity against upstream.

## Sound sets

Kliq ships its switch sets inside the app; this section is for contributors adding
a new one. A set is a folder of `<code>-down.wav` / `<code>-up.wav` files, where `<code>` is a
PC scan code (set 1). Any format that
`AVAudioFile` reads works (wav, caf, aiff, m4a, mp3), at any sample rate or channel
count; everything is converted to 48 kHz stereo float at load time.

| Codes | Keys |
|-------|------|
| 2-11 | number row (1 to 0) |
| 16-25 | q w e r t y u i o p |
| 30-38 | a s d f g h j k l |
| 44-50 | z x c v b n m |
| 14 / 15 / 28 / 41 / 57 / 58 | backspace / tab / return / backtick / space / caps lock |
| 42 / 54 | left / right shift |
| 29, 56 / 3640, 3675 / 3676 | control, option, command |
| 57416 / 57419 / 57421 / 57424 | up / left / right / down |
| 1, 59-68, 87, 88 | esc and F1 to F12 |

Missing codes fall back to a neighbouring key, so a set with 57 files still covers
the whole keyboard. Top-level effect files are also loaded: `ding` (Return),
`left-down`, `left-up`, `right-down`, `right-up` (mouse) and `click` (fallback).

Sound design by Cris. Seven recorded profiles ship with the app: Cherry, DSA, KAT,
MT3, OEM, SA, and XDA. Their per-key press and release samples, along with the bundled
mouse and Return effects, are WAV files. These are the complete product sound library.
