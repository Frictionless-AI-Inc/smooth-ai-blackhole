# SmoothAI Microphone Driver (`smooth-ai-blackhole`)

**SmoothAI Microphone** is the virtual audio driver bundled with the Smooth AI desktop app.
It is a **rebranded build of [BlackHole](https://github.com/ExistentialAudio/BlackHole)** by
Existential Audio Inc., distributed under the **GNU General Public License v3.0**.

This repository exists to satisfy the GPL-3.0 source-availability obligation (GPL §6): anyone who
receives the `SmoothAIMicrophone.driver` binary inside a Smooth AI build can obtain the complete
corresponding source here.

- **Upstream:** https://github.com/ExistentialAudio/BlackHole
- **Forked from:** BlackHole **v0.6.1** (2-channel configuration)
- **License:** GPL-3.0 — full text in [`LICENSE`](LICENSE)
- **Original copyright:** © Existential Audio Inc. / Devin Roth — preserved in the source and `LICENSE`.
- **Original upstream README:** preserved verbatim as [`README.upstream.md`](README.upstream.md).

---

## What this fork changes vs. upstream BlackHole

The BlackHole C source (`BlackHole/BlackHole.c`) is **byte-for-byte identical to upstream v0.6.1**.
All branding is applied **at build time** via the `#ifndef`-guarded customization constants that
upstream BlackHole exposes for exactly this purpose, set in
[`scripts/build-driver.sh`](scripts/build-driver.sh).

| Constant / setting | Upstream (BlackHole 2ch) | SmoothAI build |
|---|---|---|
| `kDriver_Name` | `BlackHole` | `SmoothAI Microphone` |
| `kDevice_Name` | `BlackHole 2ch` | `SmoothAI Microphone` |
| `kPlugIn_BundleID` | `audio.existential.BlackHole2ch` | `com.smoothai.driver.mic` |
| `kManufacturer_Name` | `Existential Audio Inc.` | `Smooth AI` |
| `kPlugIn_Icon` | `BlackHole.icns` | `BlackHole.icns` *(branded icon: TODO)* |
| Product name | `BlackHole.driver` | `SmoothAIMicrophone.driver` |
| `CFBundleIdentifier` | `audio.existential.BlackHole` | `com.smoothai.driver.mic` |

Channel count (2ch), sample rates, latency, and all driver logic are kept at upstream defaults.
The distinct Bundle ID (`com.smoothai.driver.mic`) ensures this driver never collides with a user's
existing BlackHole installation. The running list of changes is in [`CHANGELOG.md`](CHANGELOG.md).

---

## Building

### Requirements
- macOS with Xcode (built & verified with Xcode 26.x).
- A **Developer ID Application** signing identity in your keychain (only needed for a signed build).

### Build & sign
```bash
./scripts/build-driver.sh
```
Produces `build/Release/SmoothAIMicrophone.driver` — a universal (arm64 + x86_64) bundle signed with
the hardened runtime and a secure timestamp (i.e. notarization-ready).

Environment overrides:
```bash
# use a different signing identity
SIGN_IDENTITY="Developer ID Application: Your Name (TEAMID)" ./scripts/build-driver.sh

# build unsigned (no Developer ID required)
SKIP_SIGN=1 ./scripts/build-driver.sh
```

`scripts/build-driver.sh` is the canonical, reproducible build. It boils down to a stock
`xcodebuild` invocation plus the branding `GCC_PREPROCESSOR_DEFINITIONS` overrides and an explicit
`codesign` pass; see the script header for the exact constants and the quoting notes.

### Notarizing (for distribution)
The driver is already built in a notarization-ready state. To notarize the **standalone** driver:
```bash
ditto -c -k --keepParent build/Release/SmoothAIMicrophone.driver /tmp/SmoothAIMicrophone.zip
xcrun notarytool submit /tmp/SmoothAIMicrophone.zip --keychain-profile "<your-profile>" --wait
```
> When the driver ships **inside** the notarized Smooth AI `.app` (bundled via `extraResources`),
> it is covered by that app's notarization submission — standalone notarization is only required if
> the driver is distributed on its own.

---

## How Smooth AI uses this driver

The built bundle is installed to `/Library/Audio/Plug-Ins/HAL/SmoothAIMicrophone.driver` by the
Smooth AI app (an admin-authorized `osascript` file copy), `coreaudiod` is restarted, and the device
then appears as **"SmoothAI Microphone"** in macOS audio settings.

> **GPL separation (important):** the Smooth AI app interacts with this driver **only** through
> standard CoreAudio / Web Audio APIs (`navigator.mediaDevices`, `getUserMedia`, `setSinkId`) and
> installs it via a plain file copy (*mere aggregation*, GPL §5). It never links, embeds, imports,
> or statically/dynamically binds this driver's source or binary. This keeps the closed-source app
> and this GPL-3.0 driver legally separate.

---

## License

This program is free software, licensed under the **GNU General Public License v3.0**; see
[`LICENSE`](LICENSE) for the full text. It is distributed in the hope that it will be useful, but
WITHOUT ANY WARRANTY. Original work © Existential Audio Inc.; the Smooth AI build modifications are
documented in [`CHANGELOG.md`](CHANGELOG.md).
