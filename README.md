# Raging Thunder 2 — Native Linux ARM / PortMaster Loader

A native 32-bit ARM (`armhf`) Bionic ELF loader and SDL2/OpenGL ES 1.1 compatibility wrapper for running the Android version of **Raging Thunder 2** (Polarbit Fuse Engine) on Linux handhelds via **PortMaster**.

Maintained by **[erfan2255](https://github.com/erfan2255)**.

---

## Tested Hardware & OS

| Component | Tested Configuration |
|---|---|
| **Device** | Anbernic **RG35XX Plus** |
| **SoC / CPU** | Allwinner H700 (Quad-core ARM Cortex-A53) |
| **GPU** | ARM Mali-G31 MP2 (`libMali.so`, OpenGL ES-CM 1.1) |
| **Display** | 640 × 480 |
| **OS / CFW** | **muOS** (64-bit Linux kernel with 32-bit `armhf` userland & PortMaster) |
| **Game Version** | Raging Thunder 2 HD **v1.0.17** (32-bit Android APK containing `lib/armeabi/librthunder2play.so` and `assets/Data.vfs`) |

> Other Allwinner H700 devices (RG35XX H, RG35XX SP, RG40XX, etc.) and 32-bit `armhf` PortMaster-compatible Linux handhelds with Mali/OpenGL ES 1.1 support should also work.

---

## Requirements

### On the Handheld (Runtime)
- **PortMaster** installed with **32-bit (`armhf`) runtime support** (`PORT_32BIT="Y"`).
- **SDL2** (`libSDL2-2.0.so.0` — 32-bit `armhf`, provided by muOS / PortMaster).
- **OpenGL ES 1.1 & EGL** hardware driver (e.g., `/usr/lib32/libMali.so` on muOS / H700).
- **ALSA** audio (`libasound` via SDL2 ALSA backend).
- `unzip` (used automatically on first launch to extract `librthunder2play.so` from your APK).
- **Your own legal copy of the Raging Thunder 2 Android APK** (32-bit `armeabi` / `armeabi-v7a`, e.g., `Raging Thunder 2 HD v1.0.17`).

### For Building from Source
- An ARM 32-bit hard-float cross-compiler:
  - Linux/WSL: `gcc-arm-linux-gnueabihf`
  - Windows: [Arm GNU Toolchain](https://developer.arm.com/downloads/-/arm-gnu-toolchain-downloads) (`arm-none-linux-gnueabihf-gcc`)
- `make` (optional — can also be compiled with a single `gcc` command).
- **No `libsdl2-dev` or GLES headers required** — SDL2, EGL, and OpenGL ES 1.1 are loaded dynamically via `dlopen`.

---

## Installation (PortMaster / muOS)

> **Legal Notice:** This repository contains **only** the open-source loader, JNI/Bionic shims, and PortMaster launcher scripts. No copyrighted game assets, APKs, or proprietary `.so` binaries are included. You must supply your own Android APK.

1. Copy `Raging Thunder 2.sh` to your ports scripts directory (e.g., `/mnt/mmc/ROMS/Ports/` or `/roms/ports/`).
2. Copy the `ragingthunder2/` folder to `/mnt/mmc/ports/ragingthunder2/` (or `/roms/ports/ragingthunder2/`).
3. Place your 32-bit Android APK inside `ports/ragingthunder2/` (e.g., `ragingthunder2.apk` or `Raging-Thunder-2-HD-v1-0-17.apk`).
4. Launch **Raging Thunder 2** from your Ports menu. On first run, the launcher extracts `librthunder2play.so` into `libs.armhf/` automatically.

### Expected Directory Layout
```text
ports/
├── Raging Thunder 2.sh
└── ragingthunder2/
    ├── ragingthunder2              # Compiled armhf loader binary
    ├── ragingthunder2.gptk         # Unbound gptokeyb profile (keeps Select+Start exit)
    ├── ragingthunder2.apk          # Your own 32-bit Android APK (not included)
    ├── libs.armhf/                 # Auto-extracted librthunder2play.so
    ├── gamedata/                   # Save files & profiles (auto-created)
    └── src/                        # Loader source code & Makefile
```

---

## Controls

Controls are read natively through SDL2 GameController / Joystick:

| Input | Action |
|---|---|
| **D-Pad / Left Stick** | Steer / Navigate Menus |
| **A / D-Pad Up** | Accelerate / Confirm |
| **B / D-Pad Down** | Brake / Reverse |
| **X / Y** | Boost / Nitro |
| **L1 / R1** | Shoulder Actions |
| **Start** | Pause / Enter |
| **Select** | Back / Cancel |
| **Select + Start** | Exit to muOS / PortMaster |

---

## Building from Source

```bash
cd ragingthunder2/src
make
```

Or with an explicit cross-compiler:
```bash
arm-none-linux-gnueabihf-gcc -O2 -Wall -D_GNU_SOURCE \
  -march=armv7-a -mfloat-abi=hard -mfpu=neon -I. \
  -o ../ragingthunder2 main.c fake_jni.c bionic_loader.c -ldl -lpthread -lm
```

---

## How It Works

- **`bionic_loader.c`**: Custom 32-bit ARM ELF loader that maps `librthunder2play.so`, resolves `.rel.dyn` and `.rel.plt` (`R_ARM_RELATIVE`, `R_ARM_ABS32`, `R_ARM_GLOB_DAT`, `R_ARM_JUMP_SLOT`), flushes ARM I-cache, runs `DT_INIT_ARRAY`, and bridges Bionic-to-glibc ABI differences (`__errno`, `fstat` `struct stat` layout, `getaddrinfo` `struct addrinfo` layout, futex `pthread_mutex_*`, and GL/EGL `dlopen`/`dlsym`).
- **`fake_jni.c` / `fake_jni.h`**: Full 232-entry Android NDK-aligned `JNINativeInterface_` shim implementing `FuseEgl`, `FuseAudio`, `FuseSystem`, `NewIntArray`/`SetIntArrayRegion`, and direct `ByteBuffer` access for `AudioMix`.
- **`main.c`**: Dynamic SDL2 host providing an OpenGL ES 1.1 context, VSync-paced presentation driven by `EglUpdateDisplay`, native sample-rate SDL audio mixing (`22050 Hz` stereo), and Android `AKEYCODE_*` gamepad/keyboard translation.

---

## Troubleshooting

Check `ports/ragingthunder2/log.txt` after running the game:
- Verify your APK contains `lib/armeabi/librthunder2play.so` (or `lib/armeabi-v7a/librthunder2play.so`) and `assets/Data.vfs`.

---

## Credits

- **Port & Testing**: [erfan2255](https://github.com/erfan2255)
- **Original Game**: Polarbit (*Raging Thunder 2*)
- **Handheld Runtime**: [PortMaster](https://portmaster.games/) & [muOS](https://muos.dev/)
