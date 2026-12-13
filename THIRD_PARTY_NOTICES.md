# Third-Party Notices

Seis is distributed under the MIT License (see `LICENSE`). This document lists the open-source algorithms, shader references, and system frameworks used directly in Seis, as well as the status of optional user-supplied external runtimes.

---

## 1. Built-In Open-Source Algorithms & Shaders

### AMD FidelityFX Super Resolution (FSR 1 EASU + RCAS, FSR 3 Temporal Concepts)
- **Source:** https://github.com/GPUOpen-LibrariesAndSDKs/FidelityFX-SDK
- **License:** MIT License
- **Copyright:** Copyright (c) Advanced Micro Devices, Inc.
- **Usage in Seis:** Native Metal compute implementations of EASU spatial upscaling, RCAS adaptive sharpening, and YCoCg variance-clipped temporal accumulation in `Sources/Seis/FSRShaders.swift`.

### Qualcomm Snapdragon Game Super Resolution (SGSR v1)
- **Source:** https://github.com/SnapdragonStudios/snapdragon-gsr
- **License:** BSD 3-Clause License
- **Copyright:** Copyright (c) Qualcomm Technologies, Inc. and/or its subsidiaries.
- **Usage in Seis:** Single-pass edge-directed spatial super-resolution shader design for 2D video frames.

### NVIDIA Image Scaling (NIS)
- **Source:** https://github.com/NVIDIAGameWorks/NVIDIAImageScaling
- **License:** MIT License
- **Copyright:** Copyright (c) NVIDIA Corporation.
- **Usage in Seis:** Directional scaling and adaptive sharpening concepts implemented as pure Metal compute shaders in `Sources/Seis/FSRShaders.swift`.

### Practical-RIFE (RIFE 4.25 IFNet Architecture)
- **Source:** https://github.com/hzwer/Practical-RIFE and https://github.com/xocialize/rife-mlx
- **License:** MIT License
- **Copyright:** Copyright (c) Megvii Research / Zhewei Huang and contributors.
- **Usage in Seis:** Pure Swift + Metal `MPSGraph` IFNet 4.25 inference engine in `Sources/Seis/RIFEMetalEngine.swift`. Compatible MIT-licensed FP16 model weights (`rife425-fp16.safetensors`) are loaded from disk when supplied by the user.

### FXAA (Fast Approximate Anti-Aliasing)
- **Author:** Timothy Lottes
- **License:** Public Domain / permissive shader reference
- **Usage in Seis:** Pre-SR luma-guided anti-aliasing Metal compute pass in `Sources/Seis/FSRShaders.swift`.

### MLX-DLSS (`vfg-stream`)
- **Source:** https://github.com/iamwavecut/MLX-DLSS (upstream of https://github.com/Mappsnet7/DLSSMac)
- **License:** Apache License, Version 2.0
- **Usage in Seis:** `Tools/vfg-stream/Sources/vfg-stream/FrameGeneration.swift` and `FrameGenerationFusedConv.swift` are unmodified copies from MLX-DLSS (see `Tools/vfg-stream/NOTICE`).

### Apple System Frameworks
- Dynamically linked from macOS: `Metal`, `MetalFX`, `MetalPerformanceShaders`, `MetalPerformanceShadersGraph`, `VideoToolbox`, `CoreVideo`, `AVFoundation`, `ScreenCaptureKit`, `AppKit`, `SwiftUI`, `Accelerate`.

---

## 2. Optional External Runtimes (`Vendor/Runtimes/`)

The default source build (`./scripts/build-app.sh`) builds an open-source app bundle without embedding external runtimes. For convenience and reproducibility, this repository stores the runtime binaries and model weights Seis was tested with under `Vendor/Runtimes/` via Git LFS (embedded only when building with `SEIS_BUNDLE_RUNTIMES=1`). Alternatively, users can supply their own copies in `~/Library/Application Support/` or pick custom paths in **Settings → External Runtimes**:

- **AMD FSR 4.1.2 INT8 Lite (`fsr4-native-macos`):** Built from https://github.com/UzenUPoZiTiV4ik/fsr4-native-macos.
- **NVIDIA DLSS 4 SR Preset K (`Netal`):** Runtime from https://github.com/nschlaepfer/Netal.
- **NVIDIA DLSS 5 Neural Rendering & NVIDIA VFG (`DLSSMac` / `mlxdlss`):** MLX runtime and model weights via https://github.com/Mappsnet7/DLSSMac and https://github.com/gtrg55/dlss5-macos-overlay.
- **RIFE 4.25 Weights (`rife425-fp16.safetensors`):** MIT-licensed weights from `hzwer/Practical-RIFE`.

Upstream projects and vendors own these runtimes and weights, and their respective licenses and End User License Agreements (EULAs) apply. When external runtimes are absent, Seis automatically falls back to its built-in open-source Metal and Apple system engines.
