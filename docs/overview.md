# WireOS overview

WireOS replaces the operating system on an Anki Vector with a modern Yocto build and recompiles Anki's robot software against it. One `wire-os` build produces a single OTA file containing a boot image (kernel) and a system image (root filesystem with the robot software in `/anki`).

## Hardware and history

Vector runs a Qualcomm APQ8009 (Snapdragon 212, four Cortex-A7 cores) in the head, with a separate STM32 "body board" (syscon) that drives the motors, sensors, and backpack lights. The head talks to the body over a UART called the spine (`/dev/ttyHS0`). There are two hardware revisions, Vector 1.0 and Vector 2.0 (DDL's revision, with a different camera and display); WireOS supports both.

Anki made Vector and went out of business in 2019. Digital Dream Labs (DDL) bought the assets in 2020. The source later leaked, and a universal unlock tool followed. Only unlocked robots can install WireOS. Community docs live at https://os-vector.github.io/vector-docs.

## How WireOS differs from stock firmware

- Yocto Wrynose instead of Jethro (glibc 2.43, systemd 257), built hard-float instead of soft-float.
- Qualcomm's last downstream kernel, Linux 4.9.277 (LF.UM.8.7).
- The robot software is built with Clang 23 from the `vicos-sdk` toolchain and compiles without warnings (`-Werror`).
- Newer libraries: OpenCV 4.12, TensorFlow Lite 2.19 with a GPU delegate, protobuf, Go 1.24.
- YuNet and MobileFaceNet replace the proprietary Okao face libraries, and Picovoice Porcupine replaces the Pryon wake word engine (custom wake words supported).
- Faster debayering and an sjpeg camera stream (about 15 fps).
- `update-engine` rewritten in C++; there is no Python on the robot.
- A config web server on port 8080 (`wired`), the `purplpkg` package manager, and dev tools such as `btop`, `strace`, `rsync`, and `gdbserver`.
- The full list is in `wire-os/README.md` under "Differences compared to normal Vector FW".

## Repository map

| Path | Repository | What it is |
|---|---|---|
| `wire-os/` | lordbagel42/wire-os (fork of os-vector/wire-os) | The Yocto tree: build scripts, custom layers, kernel, Qualcomm BSP, OTA packaging |
| `wire-os/anki/victor` | os-vector/wire-os-victor | The robot software installed to `/anki` (C++ and Go). Most development happens here |
| `wire-os/anki/victor/EXTERNALS` | os-vector/wire-os-externals | Audio and animation assets; its GitHub releases also host the `vicos-sdk` toolchain |
| `wire-os/anki/wired` | os-vector/wired | Go web server on port 8080 for WireOS settings |
| `wire-os/anki/vic-cloudless` | kercre123/vic-cloudless | Fork of `vic-cloud` that does speech recognition on the robot; only in `devcloudless` builds |
| `wire-os/external/purplpkg` | purpl-org/purplpkg | Bash package manager for extra tools in `/data/purplpkg` |
| `wire-os/poky/{bitbake,openembedded-core,meta-openembedded}` | upstream Yocto | Not modified |
| `wire-os/poky/victor/meta-*` | in tree | The WireOS Yocto layers (recipes for everything above) |
| `wire-os/kernel/msm-4.9` | in tree | Linux kernel |
| `wire-os/ota/` | in tree | OTA packaging, signing keys |

Everything else at the top of `wire-os/` is the Qualcomm board support package; see [services.md](services.md#qualcomm-bsp-directories).

## What runs on the robot

systemd starts the Qualcomm and OS services, then `anki-robot.target`, which starts the Anki processes in order:

```
vic-robot -> vic-anim (stops vic-bootAnim) -> vic-engine -> vic-cloud, vic-switchboard
```

| Process | Language | Job |
|---|---|---|
| `vic-robot` | C/C++ | 200 Hz motor and sensor loop; talks to the body board over the spine |
| `vic-anim` | C++ | Animations, face display, audio (Wwise), microphones, wake word, TTS; relays messages between engine and robot |
| `vic-engine` | C++ | Behaviors and AI, vision, mapping, SDK interface; dev web server on port 8888 |
| `vic-cloud` | Go | Voice, settings documents (jdocs), and tokens; also runs the SDK gateway on port 443 |
| `vic-switchboard` | C++ | Bluetooth LE pairing and Wi-Fi setup |
| `update-engine` | C++ | Downloads and installs OTAs |
| `wired` | Go | Port 8080 settings server (outside `anki-robot.target`) |

The processes talk over Unix sockets in `/dev/socket/`. Details are in [victor.md](victor.md).

## Versions

- `wire-os/ANKI_VERSION` (currently `3.0.2`) is the OS version prefix. A build with increment N reports `3.0.2.N` plus a suffix (`d` for dev).
- `wire-os/VICTOR_COMPAT_VERSION` (currently `210`) must equal `wire-os/anki/victor/VICTOR_COMPAT_VERSION`. The build refuses to start otherwise, and victor's deploy script refuses to deploy to a robot whose `/etc/victor-compat-version` differs. Bump both together when victor needs a newer OS.
