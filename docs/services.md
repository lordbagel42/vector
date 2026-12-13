# Other WireOS components

These are the parts of `wire-os/` outside the robot software ([victor.md](victor.md)) and the Yocto layers ([building.md](building.md)). Paths are relative to `wire-os/`.

## wired: settings server on port 8080 (`anki/wired`)

`wired` is a Go 1.24 daemon (`main.go`) that serves the static UI in `/etc/wired/webroot` (source `webroot/`, one JS file per feature) on port 8080. Each feature is a "mod" in `mods/*.go` that implements the `Modification` interface in `vars/mod.go` and is mounted at `/api/mods/<Name>/...`. Responses are `{"status": "success"|"error", "message": ...}`.

| Mod | What it does |
|---|---|
| `FreqChange` | CPU and RAM clock profile: 0 = 533 MHz (default), 1 = 729.6 MHz, 2 = 1267.2 MHz with performance governor. Reapplied at boot |
| `WakeWordPV` | Custom wake word. Sends the phrase to `http://pvic.xyz:8079/wakeword-pv/create-model` and saves the returned model to `/data/data/com.anki.victor/persistent/picovoice/custom_1-5-0.ppn` |
| `SensitivityPV` | Wake word sensitivity |
| `AutoUpdate` | Opts out of auto-update with `/data/data/user-do-not-auto-update` |
| `JdocSettings`, `MoreJdocSettings` | Location, timezone, units, eye color, and volume, through the gateway's `/v1/update_settings` |
| `Faces` | List, rename, delete, and enroll faces through the SDK |

`wired` controls the robot only through local interfaces: the SDK gateway on `localhost:443` (token from `/run/vic-cloud/perRuntimeToken`), files under `/data/data/com.anki.victor/persistent/`, `systemctl` on `anki-robot.target`, and sysfs. It keeps its own state in `/data/wired/mods/`. It runs as root from `wired.service` under `multi-user.target`, so it keeps running when the robot software is stopped.

To build: `make` (cgo off, ARMv7, using the Go that the victor build downloads to `~/.anki/go`). `send_to_bot.sh` copies a build to a robot. `pv-model-server/` is the server side of the custom wake word feature; it runs on an x86 server, not the robot. `iptables.rules` lists every port the robot uses, but no recipe installs it.

To add a mod: create `mods/<Name>.go` implementing `Modification`, register it in `main.go`, and add a JS file and UI section in `webroot/`.

## vic-cloudless: voice on the robot (`anki/vic-cloudless`)

`vic-cloudless` is a fork of `vic-cloud` that does speech-to-text and intent matching on the robot instead of sending audio to a server. It uses sherpa-onnx with a Citrinet-256 model (expected at `/sherpa/citrinet-256-ls/`), wire-pod's intent list (`en-US.json`, downloaded at build time) and wire-pod's matching logic (`internal/voice/vtr/`), and Nominatim plus Open-Meteo for weather. Everything else, including the `/dev/socket/` IPC, is the same as stock `vic-cloud`.

It ships only in `./build/build.sh -bt devcloudless` images; normal `dev` builds use stock `vic-cloud`. Build it alone with `make` (it fetches its own older toolchain, vicos-sdk 5.3.0-r07) and push it with `deploy.sh <ip>`. The Yocto recipe does not appear to install the speech model or onnxruntime libraries, so a `devcloudless` image may need them copied in by hand; this is unconfirmed.

## purplpkg: package manager (`external/purplpkg`)

`purplpkg` (alias `ppkg`) is a single Bash script, `bash/purplpkg.sh`, installed as `/usr/sbin/purplpkg`. A package is a `.ppkg` tarball extracted into `/data/purplpkg`, which is on `PATH`; the script records a version and a file list per package. Commands: `install`, `remove`, `update`, `upgrade`, `list-installed`, `list-available`, and `utility install-wireos-recovery`. On WireOS it always uses the hard-float mirror at `https://www.skittle.dev/vector-mirror-hfp/`. It checks no signatures or checksums. The `go/` directory is an unfinished port.

## Smaller Anki programs (`anki/*`)

| Directory | Language | Purpose |
|---|---|---|
| `rampost` | C | Runs at early boot from the initramfs. Talks to the body board, updates its firmware, shows boot error screens, detects recovery mode (`anki.unbrick` on the kernel command line). Also builds `animfail` |
| `user-data-locker` | C++ | Stores the passphrase that encrypts `/data`, using the Qualcomm keymaster and the `switchboard` partition |
| `vic-christen` | C++ | Gives a new robot its "Vector X1Y2" name, stored in the `switchboard` partition |
| `fault-code` | Bash | Shows a fault code on the face, stops or restarts the robot software, writes reports to `/data/fault-reports` |
| `anki-crash-log` | Bash | Saves the tail of `/var/log/messages` next to each crash dump |
| `rebooter` | Bash | Nightly maintenance reboot between 1 and 5 AM. Blocked by `/data/inhibit_reboot` or `/run/inhibit_reboot`. `rebooter.py` is the old version |
| `anki-ble` | C++ | Source for `ankibluetoothd` (BLE daemon) and `viccubetool`. No recipe builds it; the image ships a prebuilt `ankibluetoothd` because the GCC 15 build cannot talk to the BLE library |

The `voff` command and `libpvictor` come from another repository, os-vector/libpvictor, which the recipe `poky/victor/meta-anki/recipes/libpvictor/libpvictor.bb` fetches.

## Qualcomm BSP directories

Most top-level directories in `wire-os/` are the Qualcomm APQ8009 board support package from the leaked `vicos-oelinux`. Recipes in `meta-qcom` and `meta-qcom-prop` build them. Normal WireOS work never touches them.

| Directory | Contents | When you might touch it |
|---|---|---|
| `prebuilt_HY11/` | Proprietary binaries copied into the image: Adreno GPU, camera (`mm-camera`), `ankibluetoothd`, `hci-qcomm-init`, FastCV | Replacing a blob |
| `qcom-opensource/`, `mdm-init/` | Wi-Fi driver (prima/pronto) and Wi-Fi init scripts | Wi-Fi problems |
| `vendor/` | Qualcomm vendor code, including `libroboticscamera` | Camera work |
| `system/` | Android `system/core` (adb, logwrapper, libcutils), BT, extras | Rarely |
| `hardware/`, `audio/` | Android HAL interfaces and Qualcomm HALs; audio HAL | Audio or HAL bring-up |
| `kernel/` | Linux 4.9 | Kernel work ([building.md](building.md#kernel)) |
| `security/` | QSEECom, keymaster, TrustZone clients | Keymaster issues |
| `android_compat/`, `frameworks/`, `data/`, `diag/`, `display/`, `filesystems/`, `mdm-ss-mgr/`, `qmi/`, `qmi-framework/`, `remotefs/`, `time-services/` | Android build shims, framework libraries, modem data services, diagnostics, libdrm, mtd-utils, subsystem restart, QMI, modem storage, time daemon | Practically never |
| `external/` | BlueZ, bspatch, fake-hwclock (the robot has no RTC), libselinux, libunwind, paycheck, safe-iop, purplpkg | Rarely |
