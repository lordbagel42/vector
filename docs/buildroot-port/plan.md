# WireOS on Buildroot: port plan

The goal is a WireOS dev OTA built with Buildroot instead of Yocto: one that runs on a real Vector and builds on an ordinary Linux x86_64 machine (target: under about 30 GB of disk and under about 2 hours cold). The Yocto build in `wire-os/` stays untouched and remains the reference.

Read [../debian-migration/findings.md](../debian-migration/findings.md) first; it explains the constraints (glibc, systemd on kernel 4.9, the soft-float blob shim, the Android-style libraries). Read [../building.md](../building.md) for how the Yocto build and OTA work today.

## Ground truth: the real image

`reference/` holds a survey of the real WireOS 3.0.2.36d dev image, the thing we are reproducing:

- `image-files.txt`: every path with mode, owner, and size (`mode uid:gid size path`).
- `image-symlinks.txt`: every symlink and its target.
- `enabled-units.txt`: which systemd units are enabled, by target.
- `elf-abi.tsv`: every ELF with its interpreter, float ABI (`?` means soft-float blob), and newest `GLIBC_` symbol.

When unsure what a package must install, where, or with what owner and mode, match this list. When the Yocto recipe and the image disagree, the image wins.

## Decisions already made

- **Buildroot 2026.02.3** (LTS), downloaded by `buildroot/build.sh`. Changes to Buildroot itself go in `buildroot/patches-buildroot/NNNN-*.patch` (applied in order on first extract; delete `buildroot/.buildroot-*` to reapply).
- **Toolchain:** Buildroot internal toolchain, glibc 2.43 (bumped from this release's 2.42 via a patches-buildroot patch; victor built with the vicos-sdk and the shipping image's libc are 2.43), C++, Cortex-A7 NEON-VFPv4 hard-float, **kernel headers 5.10** (userspace needs post-4.9 APIs such as `TIOCGPTPEER` for systemd 257), with glibc's minimum kernel pinned to **4.9** (Yocto's `OLDEST_KERNEL`), so the image still runs on the 4.9 kernel. Keep 32-bit `time_t` (`BR2_TIME_BITS_64` off): the 4.9 kernel lacks the time64 syscalls.
- **Init: systemd 257**, the version WireOS runs today. Buildroot 2026.02 ships systemd 258.7, which needs kernel 5.4+ at runtime (it refuses older kernels even though it becomes selectable with 5.10 headers). The foundation area pins it back to 257.x with a Buildroot patch. Do not switch init systems.
- **Kernel:** `wire-os/kernel/msm-4.9` with the layer defconfig `wire-os/poky/victor/meta-qcom/recipes-kernel/linux-msm/linux-msm-4.9/apq8009-robot/defconfig`, `zImage` with `qcom/apq8009-robot-anki-vector.dtb` appended, packed by `mkbootimg` with the exact command line in the findings doc. No ramdisk.
- **OTA:** reuse `wire-os/ota/Makefile` unchanged (`devsign`, then `ANKIDEV=1 make`), fed by the Buildroot boot image and ext4 rootfs. Dev builds only for now.
- **Soft-float blobs:** reuse WireOS's `sfpshim` approach (`meta-qcom/classes/sfpshim.bbclass`, `meta-qcom-prop/recipes-hal/sfpshim/`). No armel multiarch.
- **Victor (`/anki`) keeps its own build** (`build-victor.sh` with the vicos-sdk Clang). It becomes one Buildroot package that calls victor's scripts, like `victor.bb` does today.
- Sources come from the `wire-os` submodule through `$(WIREOS_SRC)` (defined in `buildroot/external.mk`), with `<PKG>_SITE = $(WIREOS_SRC)/<dir>` and `<PKG>_SITE_METHOD = local`. Do not copy wire-os sources into `buildroot/`.

## Layout and ownership

Everything lives in `buildroot/`, a `BR2_EXTERNAL` tree named `WIREOS`. Each area owns its files exclusively, so areas never edit the same file:

| Area | Owns | Covers (Yocto recipe names) |
|---|---|---|
| `foundation` | `build.sh`, `configs/vector_defconfig`, `board/vector/` (post-build and post-image scripts), `patches-buildroot/`, `external.*`, root `Config.in`, `package/foundation/` | Toolchain, systemd 257 pin, kernel (`linux-msm`) and modules, `mkbootimg`, boot image signing and OTA packaging, rootfs image, Dockerfile for building |
| `base` | `package/base/`, `configs/fragments/base.config`, `board/vector/rootfs-overlay-base/` | Stock packages Buildroot already has: busybox, bash, sudo, openssh (with WireOS sshd config, fixed host keys, root `authorized_keys` from `meta-qcom/recipes-connectivity/openssh/`), tzdata, ca-certificates, iproute2, iptables, e2fsprogs, cryptsetup, chrony, syslog-ng, logrotate, curl, openssl, sqlite, libjpeg-turbo, libwebp, gnutls, glib, libnl, liburcu, libunwind, libatomic, alsa-utils, avahi, dev tools (htop, btop, nano, vim, rsync, strace, gdbserver, lsof, procps, jq, attr, libcap), `base-files` equivalents (fstab, `/etc/profile` aliases, mount points), `volatile-binds` |
| `android` | `package/android/`, `configs/fragments/android.config` | Qualcomm/Android open userspace from `meta-qcom`: liblog, libcutils, logwrapper, `system-core-logd`, `system-core-leprop`, `system-core-adbd`, `system-core-usb`, `system-core-post-boot`, `system-conf`, `system-prop`, `start-scripts-find-partitions`, `start-scripts-firmware-links`, `start-scripts-userfs-reset`, `emr-cat`, `bt-property`, `libbt-vendor`, `fluoride`, `securemsm-noship`, and whatever `android_compat` pieces those need |
| `qcom-prop` | `package/qcom-prop/`, `configs/fragments/qcom-prop.config` | `meta-qcom-prop` prebuilts installed from `wire-os/prebuilt_HY11/`: `sfpshim` (library plus the patch helper other packages call), `adreno`, `mm-camera` (and the `mm-anki-camera` / `mm-qcamera-daemon` services), `ankibluetoothd`, `hci-qcomm-init`, and their units |
| `wifi` | `package/wifi/`, `configs/fragments/wifi.config` | `wcnss`, `wlan-opensource` (Prima `wlan.ko`, built against the foundation kernel), wpa_supplicant **2.6** and connman **1.36** (pinned; newer versions break this driver), connman-client, iw, `ankiwifi`, `wipe-all-wifi-configs`, the `enable-wifi` unit |
| `wireos` | `package/wireos/`, `configs/fragments/wireos.config` | `meta-vicos` and `meta-anki` system pieces: `extra-conf` (system units and `/etc/initscripts`), `initscript-anki`, `rampost`, `animfail`, `user-data-locker`, `vic-christen`, `update-engine` (bootctl-anki, sysswitch, boot-successful), `anki-update-engine` units, `update-os`, `fake-hwclock`, `rebooter`, `fault-code`, `anki-crash-log`, `wireutils`, `vector-motd`, `neofetch`, `purplpkg`, `anki-version` (os-version files), `iptables-persistent` rules |
| `anki` | `package/anki/`, `configs/fragments/anki.config` | `victor` (calls `build-victor.sh`; needs the `EXTERNALS` submodule), `anki-robot-target` and every `vic-*` unit recipe, `vic-gateway-cert`, `wired`, `libpvictor` (fetched from os-vector/libpvictor at the recipe's SRCREV), the users and groups victor needs (anki 2901, robot 2902, engine 2903, bluetooth 2904, net 2905, cloud 888, camera 2907, …), and `/anki` ownership and modes from `victor_canned_fs_config` |

Conventions for every area:

- One directory per package: `package/<area>/<name>/{Config.in,<name>.mk}`, prefixed `wireos-` where the name would clash with a Buildroot package. `external.mk` includes every `package/*/*/*.mk` automatically; add `source` lines only to your own `package/<area>/Config.in`.
- Enable your packages and any stock Buildroot packages your area needs only in `configs/fragments/<area>.config`. `build.sh` concatenates the base defconfig with all fragments; run `RECONFIGURE=1 buildroot/build.sh` after changing one.
- Declare users and groups with `<PKG>_USERS`, file modes with `<PKG>_PERMISSIONS`, and systemd units with `<PKG>_INSTALL_INIT_SYSTEMD`. Enable units with explicit `.wants` symlinks to match `reference/enabled-units.txt`.
- Install per-file post-processing (such as the sfpshim patch) from the package's own install step, not from the shared post-build script.
- No Python in the target image. Python on the build host is fine.

## Workflow

- Work on the branch **`buildroot-port`** of `lordbagel42/vector`. Commit only inside the files your area owns, rebase onto `origin/buildroot-port` before each push, and push small commits. If you genuinely need a change in another area's files, message the coordinating thread instead of editing them.
- Initialize submodules as described in the root `AGENTS.md`. The `anki` area also needs `anki/victor/EXTERNALS`.
- Build with `buildroot/build.sh` (all) or `buildroot/build.sh <pkg>` (one package and its dependencies). The first build compiles the toolchain; keep `BR2_DL_DIR` and the ccache directory between builds.
- Host prerequisites beyond Buildroot's usual ones: `wireos-victor` builds in place in the submodule with its own SDK, so it needs bash, coreutils (env, dirname, basename, mkdir, cp, rm, chmod, tar, gzip, unzip) and network access on first build (SDK/Go/protoc downloads into `$(BASE_DIR)/anki-deps`); ninja, cmake and python3 come from Buildroot host packages (`host-ninja`, `host-cmake`, `host-python3`) and are put first on the scrubbed PATH the victor scripts run with (Buildroot has no host git/wget package, so those stay host prerequisites). The OTA step (`wire-os/ota/Makefile`) also needs `shasum` (Perl's Digest::SHA; Fedora `perl-Digest-SHA`). Without it the build still succeeds, but it writes empty `sha256=` lines into `manifest.ini`, and the robot rejects the OTA. Check that `tar xOf <ota> manifest.ini` has two non-empty `sha256=` lines.
- **Done for an area** means: every package in its row builds from a clean output directory as part of a full `buildroot/build.sh`, the installed files match `reference/image-files.txt` for that area (paths, owners, modes; list intentional differences), and nothing in the image needs a newer glibc than the toolchain's (`readelf -V`).
- Nothing in an orb can boot the robot. Never deploy, flash, or install anything. Hardware checks are done by raygen; when something can only be confirmed on the robot, write the exact commands for him in your report.

## Hardware milestones (checked by raygen, in order)

1. Boots and accepts SSH.
2. Wi-Fi connects.
3. `systemctl --failed` is empty.
4. `vic-robot` talks to the body board.
5. Full `anki-robot.target` runs: face animates, responds to "Hey Vector".

## Reporting

When an area is done, or blocked on another area or on a decision, send the coordinating thread a short message: what works, the commits, what differs from the reference image, what you could not verify, and the exact hardware checks raygen should run.
