<div align="center">

<img src="assets/logo.png" alt="Seis app icon" width="128"/>

# Seis

**Real-time upscaling and AI frame generation for HDMI capture cards, displays, and windows on Apple Silicon.**

Play your console, external PC, or Mac games sharper and smoother — through a capture card or live macOS window/display capture — with almost no added latency.

[![Latest release](https://img.shields.io/github/v/release/frankberliner/seis?style=flat-square&label=download&color=0A84FF)](https://github.com/frankberliner/seis/releases/latest)
[![macOS](https://img.shields.io/badge/macOS-27%2B-000000?style=flat-square&logo=apple&logoColor=white)](https://www.apple.com/macos/)
[![Swift](https://img.shields.io/badge/Swift-6.4-F05138?style=flat-square&logo=swift&logoColor=white)](https://www.swift.org/)
[![License](https://img.shields.io/badge/license-MIT-34C759?style=flat-square)](LICENSE)
[![Follow @itsberliner](https://img.shields.io/badge/%40itsberliner-000000?style=flat-square&logo=x&logoColor=white)](https://x.com/itsberliner)

<br/>

<img src="assets/screenshot.jpg" alt="Seis running live HDMI capture with 2× Frame Generation, floating control bar, and Settings inspector" width="900"/>

</div>

## Features

- **Capture cards, displays, and windows.** Captures UVC HDMI capture cards (`AVCaptureSession` or low-latency `CoreMediaIO`) as well as any macOS display or individual application window via `ScreenCaptureKit`, with hardware downscale presets (1440p, 1080p, 900p, 720p) for fast AI processing on Retina screens.
- **10 upscalers.** MetalFX Spatial and Temporal, Qualcomm SGSR, AMD FSR 1 and FSR 3, NVIDIA NIS, and Apple AI Super Resolution are built in. Most cost 0.6–2.4 ms per frame.
- **Frame generation at 2×, 3× and 4×.** FSR 3 Optical Flow, Apple VideoToolbox, MetalFX Frame Interpolator, and Apple AI Cinematic FRC are built in.
- **Direct-to-Display.** In fullscreen, with the HUD hidden, frames go straight to a Metal layer with no UI on top. VSync can be turned on or off.
- **Made for 30 fps console games.** Seis drops the repeated frames that consoles send over 60 Hz HDMI, so frame generation turns 30 fps into a smooth 60, 90 or 120 fps.
- **Auto Signal Range.** Samples live luma levels on capture cards to detect Limited (16–235) vs Full (0–255) range automatically, preventing crushed blacks or washed-out highlights.
- **Live Image Adjustments.** Photo-editor style color controls (exposure, brightness, contrast, highlights, shadows, saturation, vibrance, warmth, tint, and gamma) applied directly in the final Metal presentation pass with zero extra GPU pass overhead.
- **HUD Lock.** Scoreboards, crosshairs and other static overlays stay sharp while frames are generated.
- **Live latency HUD.** Shows output, source, game, and generated FPS, late/busy drop rates, app and end-to-end latency, and timing for each stage.
- **Optional extra runtimes.** You can plug in your own copies of FSR 4, DLSS 4, NVIDIA VFG, RIFE 4.25 or DLSS 5. If one is missing, Seis falls back to a built-in engine.

## Download

1. Download **`Seis.dmg`** from the [latest release](https://github.com/frankberliner/seis/releases/latest).
2. Open it and drag **Seis** into the **Applications** folder.
3. Release builds are not notarized, so remove the quarantine flag once before the first launch:

   ```sh
   xattr -dr com.apple.quarantine /Applications/Seis.app
   ```

4. Connect your capture card (or pick a display/window source), open Seis and press `⌘R`.

**Requirements:** an Apple Silicon Mac running macOS 27 or later. Works with any UVC HDMI capture card, or directly with macOS displays and windows via ScreenCaptureKit.

## Keyboard Shortcuts

| Shortcut | Action |
|---|---|
| `⌘R` | Start or stop capture |
| `⌘,` | Show or hide Settings |
| `⇧⌘H` | Show or hide the HUD (hiding it in fullscreen turns on Direct-to-Display) |
| `⌃⌘F` | Toggle full screen |

> **Tip for 30 fps console games:** keep your capture card at **60 Hz** and leave **Duplicate Frame Removal** on (the default). Native 60 fps games are not affected.

## Build from Source

You need Xcode 27 (Swift 6.4).

```sh
git clone https://github.com/frankberliner/seis.git
cd seis
./scripts/build-app.sh      # builds build/Seis.app
open build/Seis.app
```

```sh
./scripts/make-dmg.sh                                        # package build/Seis.dmg
open build/Seis.app --args -autostart YES -fullscreen YES    # start capturing in fullscreen
SEIS_STATS=1 build/Seis.app/Contents/MacOS/Seis -autostart YES   # print latency stats
```

`build-app.sh` signs the app with the first `Apple Development` or `Developer ID Application` identity in your keychain, so camera and microphone permissions survive rebuilds. Set `SEIS_SIGN_ID` to choose a different identity.

<details>
<summary><b>Benchmarks</b> (Apple M6, macOS 27.3)</summary>

<br/>

All timings were measured on real hardware with Metal, VideoToolbox, MPSGraph and MLX.

**Upscaling**

| Engine | Time | Notes |
|---|---:|---|
| Bilinear | ~0.2 ms | No overhead |
| Qualcomm SGSR v1 | 0.61–0.69 ms (720p → 1080p), 2.81 ms (1080p → 4K) | No ghosting |
| AMD FSR 1 (EASU + RCAS) | 0.84–1.15 ms (720p → 1080p) | |
| MetalFX Spatial (+ RCAS) | 1.38–1.79 ms (720p → 1080p) | Adjustable sharpness |
| MetalFX Temporal | ~1.5 ms | Zero motion or hardware optical flow |
| Apple AI Super Resolution | 1.85–1.94 ms (720p → 1080p) | Source up to 1280 px wide |
| AMD FSR 3 (Temporal + RCAS) | 1.98–2.38 ms (720p → 1080p) | |
| FXAA + NVIDIA NIS | 1.70–5.89 ms (1080p → 4K) | |
| AMD FSR 4.1.2 INT8 Lite *(BYO)* | 5.25–6.06 ms (720p → 1080p) | |
| NVIDIA DLSS 4 Preset K via Netal *(BYO)* | 26.6–36.0 ms (720p → 1080p) | Highest quality |

**Frame generation**

| Engine | Time | Multiplier |
|---|---:|---|
| FSR 3 Optical Flow *(default)* | 0.4–2.3 ms + ~2.0 ms on the Media Engine | 2× / 3× / 4× |
| Apple VT Low Latency | 2.72 ms (720p 2×), 7.74 ms (1080p 2×) | 2× / 3× / 4× |
| MetalFX Frame Interpolator | ~2.5–5.7 ms | 2× |
| NVIDIA VFG *(BYO)* | 12.7–13.7 ms (720p), ~25 ms (1080p) | 2× / 3× / 4× |
| RIFE 4.25 *(BYO weights)* | 13.34 ms (1080p Fast) | 2× / 3× / 4× |
| Apple AI Cinematic FRC | ~13.4 ms (1080p) | 2× / 3× / 4× |

**Neural rendering**

| Engine | Time |
|---|---:|
| NVIDIA DLSS 5 NR *(BYO)* | ~63.7 ms (1280×720) |

</details>

<details>
<summary><b>Optional external runtimes</b></summary>

<br/>

Seis is an experimental, non-commercial project. For convenience, this repository includes the runtimes it was tested with under `Vendor/Runtimes/` (stored with Git LFS). Upstream projects own these runtimes, and their own licenses apply. The FSR 4 runtime is built from [fsr4-native-macos](https://github.com/UzenUPoZiTiV4ik/fsr4-native-macos) v4.7 with `scripts/update-fsr4.sh`. NVIDIA VFG runs on `vfg-stream` ([`Tools/vfg-stream`](Tools/vfg-stream), built with `scripts/build-vfg-stream.sh`). It is a leak-free port of [DLSSMac](https://github.com/Mappsnet7/DLSSMac)'s `framegen-stream` and produces identical output. The default build does not embed any runtimes. To use your own copies instead, put them under `~/Library/Application Support/` or choose their paths in **Settings → External Runtimes**:

```text
FSR4/   libfsr4_seis.dylib, build/                   # FSR 4.1.2 INT8 Lite
Netal/  libnetal_sr.dylib, sr-runtime/               # DLSS 4 Preset K
DLSS5/  runtime/mlxdlss, models/NeuralRendering.dlssmodel
VFG/    dlssg-weights-fp16.safetensors
RIFE/   rife425-fp16.safetensors
```

Build with `SEIS_BUNDLE_RUNTIMES=1 ./scripts/build-app.sh` to embed them in the app (release builds do this). FSR 4 compiles its shaders the first time it is used at each resolution, which takes a few seconds and needs `python3` from the Xcode Command Line Tools (`xcode-select --install`). Missing runtimes show as *Not installed* and fall back to a built-in engine.

</details>

<details>
<summary><b>How it works</b></summary>

<br/>

```mermaid
flowchart LR
    CAP["Capture<br/>AVCapture / CoreMediaIO / ScreenCaptureKit"] --> D5["DLSS 5 NR<br/>(optional)"]
    D5 --> DEDUP["60→30 dedup<br/>& scene cut"]
    DEDUP --> FG["Frame generation"]
    FG -->|"FG off"| TSR["Temporal / neural SR"]
    FG -->|"FG on"| SSR["Spatial SR"]
    TSR --> DISP["Metal layer<br/>Color grading & Direct-to-Display"]
    SSR --> DISP
```

- When frame generation is on, real and generated frames both go through the same spatial upscaler, so there is no flicker between them.
- GPU frame generation engines convert YUV capture buffers to BGRA inside the Metal command buffer, with no extra copy.
- Optical flow runs on the Apple Media Engine in both directions at once (~2 ms at 1080p).
- Audio runs in its own capture session, so audio clock drift never affects video timing.

</details>

## License

Seis is released under the [MIT License](LICENSE). See [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) for third-party code.

Built on [Qualcomm SGSR](https://github.com/SnapdragonStudios/snapdragon-gsr), [AMD FidelityFX FSR](https://github.com/GPUOpen-Effects/FidelityFX-FSR), [NVIDIA Image Scaling](https://github.com/NVIDIAGameWorks/NVIDIAImageScaling), [Practical-RIFE](https://github.com/hzwer/Practical-RIFE) and [rife-mlx](https://github.com/xocialize/rife-mlx). Runtime bridges and ideas came from [fsr4-native-macos](https://github.com/UzenUPoZiTiV4ik/fsr4-native-macos), [Netal](https://github.com/nschlaepfer/Netal), [MLX-DLSS](https://github.com/iamwavecut/MLX-DLSS), [DLSSMac](https://github.com/Mappsnet7/DLSSMac), [dlss5-macos-overlay](https://github.com/gtrg55/dlss5-macos-overlay), [maclauncher](https://github.com/procrastinine/maclauncher) and [Veyra-NRVideo](https://github.com/Likely7/Veyra-NRVideo).

---

<div align="center">

Follow updates on X:

[![Follow @itsberliner on X](https://img.shields.io/badge/Follow_%40itsberliner-000000?style=flat-square&logo=x&logoColor=white)](https://x.com/itsberliner)

</div>
