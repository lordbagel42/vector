# Replacing Yocto with Debian: Step 1 findings

**A Debian rootfs is workable, but no Debian release fits WireOS as it is today.** Trixie's systemd boots on kernel 4.9, but its glibc (2.41) is older than the one the current `/anki` binaries need (2.42). Forky's glibc (2.43) matches, but its systemd 262 needs kernel 5.10 or newer. Either victor gets rebuilt against a trixie sysroot, or the image drops systemd and rewrites every unit. The soft-float blob problem and the systemd-on-4.9 problem are smaller than feared: WireOS already solves both.

These findings come from the real WireOS 3.0.2.36d dev OTA (`http://ota.pvic.xyz/vic/latest/dev.ota`, decrypted with the repo's OTA tooling and mounted read-only) and from the Yocto layers at the pinned `wire-os` commit. Nothing ran on a robot. The image survey script is `.amp/in/orb-backup/elfscan.sh` in the thread that wrote this.

## Init and services already run systemd 257 on this kernel

The image runs systemd 257.8 on kernel 4.9.277, with only OpenEmbedded's stock portability patches (`meta-vicos/recipes-core/systemd/`). Debian trixie ships systemd 257.13, so the init system itself should boot. Debian builds systemd with different options than Yocto, though, so confirm on hardware before relying on it.

systemd 258 dropped cgroup v1 and set a 5.4 minimum kernel; 260 raised that to 5.10. Debian forky has 262 and sid 263, so **neither can boot this kernel**. A forky or sid base therefore means Devuan or another non-systemd init.

The Anki processes start from `anki-robot.target` (`vic-robot`, `vic-anim`, `vic-engine`, `vic-cloud`, `vic-switchboard`, `vic-init`, `vic-gateway-cert`). `vic-bootAnim` and `rampost` start in `sysinit.target`. Most Anki units run their binary through Android's `logwrapper`. A non-systemd port would need to rewrite about 40 WireOS units: the Anki set, plus `ankiinit`, `mount-data`, `partition-links`, `setup-persist`, `wcnss_wlan`, `enable-wifi`, `leprop`, `logd`, the camera daemons, and the update-engine units.

## glibc decides which Debian release works

| What | Newest glibc symbol it needs |
|---|---|
| Qualcomm and Anki prebuilt blobs (camera, GPU, BLE) | 2.17 or older |
| Most `/anki` binaries | 2.34–2.38 |
| `vic-robot`, `vic-switchboard`, `vic-rescue`, `libankiutil.so`, `libosState.so` | **2.42** |
| Yocto-built OS userspace (PAM, shadow, glib, gnutls, alsa) | up to 2.43 |

Debian trixie has glibc 2.41, forky (testing) has 2.43, and sid has 2.43, with 2.44 in experimental.

- **Trixie:** victor must be rebuilt against a Debian armhf sysroot. That means replacing the sysroot in the `vicos-sdk` toolchain while keeping its Clang. The blobs are fine.
- **Forky:** today's `/anki` should load unchanged, but forky's systemd cannot boot, so the init must change.

## Soft-float blobs are already handled; no armel multiarch needed

About 65 proprietary libraries and binaries are still soft-float ARM: Adreno GPU and OpenCL, the whole `mm-camera` stack, `ankibluetoothd`, `hci_qcomm_init`, and QSEECom. WireOS runs them on its hard-float system with a shim:

- `meta-qcom/classes/sfpshim.bbclass` runs `patchelf` on each blob at install time. It changes the interpreter to `/lib/ld-linux-armhf.so.3`, renames float-taking libm imports to `__sfp_*` wrappers, and adds `libsfpshim.so`.
- The shim's source is `meta-qcom-prop/recipes-hal/sfpshim/` (`sfpshim.c`, `sfpshim_cxx.cpp`, `shimcsu.c`, `rename.map`, `float-syms.txt`).

This is a shell function plus a small C library, so it ports to a Debian build as is. Debian packages `patchelf`.

## The blobs and victor still need Android-style libraries

The blobs and victor link against libraries Yocto builds from `system/core` and `android_compat`: `liblog`, `libcutils`, `libhardware`, `libbtnv`, `libsync`, and `logwrapper`. 21 `/anki` libraries need `liblog.so.0`. The system also runs `leprop-service` (an Android-like property store; `ankiinit` sets the hostname from `anki.robot.name`) and `logd`. None of these are in Debian, so each has to be ported once to a plain Makefile.

Everything else `/anki` loads from the OS has a Debian armhf package with the same soname: zlib, curl, OpenSSL 3, nghttp2, sqlite3, turbojpeg, jpeg62, glib, libffi8, alsa, mpg123, bz2, lzma, zstd, and nongnu `libunwind.so.8`. There are two exceptions:

- `libpcre.so.1`, used by `vic-switchboard`, `vic-rescue`, and libselinux. Debian dropped PCRE1.
- The LLVM runtime (`libc++.so.1`, `libc++abi.so.1`, `libunwind.so.1`). `victor.bb` copies it from the vicos-sdk into `/usr/lib`; it could ship in `/anki/lib` instead.

OpenCV 4.12, the Alexa SDK, civetweb, and the TFLite runtime are bundled inside `/anki/lib` or linked statically, so they don't depend on the OS.

## The image fits easily

The system image is an 800 MiB ext4 (`SYSTEM_SIZE_EXT4 = 838860800`) with a dm-verity tree appended (845,475,840 bytes in total). The current image uses 344 MB: `/anki` is 194 MB and `/usr` is 140 MB. A Debian minbase plus systemd, connman, wpa_supplicant, openssh, and the Android compatibility libraries should land well under the 606 MB left over once `/anki` is in.

## Kernel and boot image

- The source is `kernel/msm-4.9` (4.9.277). The config is the full `.config` at `meta-qcom/recipes-kernel/linux-msm/linux-msm-4.9/apq8009-robot/defconfig`, not `msm8909_defconfig`.
- The image is `zImage` with `qcom/apq8009-robot-anki-vector.dtb` appended, packed by `mkbootimg` with page size 2048, base `0x81C00000`, **no ramdisk**, and the command line `console=ttyMSM0,115200n8 loglevel=4 ro androidboot.hardware=qcom androidboot.bootdevice=7824900.sdhci ehci-hcd.park=3 msm_rtb.filter=0x37 lpm_levels.sleep_disabled=1 mem=511M firmware_class.path=/lib/firmware/image watchdog_v2.enable=0 kgsl.mmutype=iommu`.
- Wi-Fi needs the out-of-tree Prima driver `wlan.ko` (from `qcom-opensource/wlan/prima`), built against the same kernel tree, plus the WCNSS firmware from the `modem` partition (`/firmware`).
- **Dev builds still sign the boot image**, with `ota/vble-qti.key`, by appending an RSA signature padded to 2048 bytes. `ota/Makefile`'s `devsign` target does this and can be reused unchanged.

## OTA packaging can be reused as is

`ota/Makefile` only needs a signed `apq8009-robot-boot.img` and a raw ext4 system image. It produces a tar of `manifest.ini` plus gzipped, AES-256-CTR-encrypted boot and system images. The real name is `_build/vicos-<os-version>.ota`, not `3.0.1.<n>.ota`. The on-robot `update-engine` writes the inactive A/B slots and does not check manifest signatures.

## Minimum ports for the first boot milestones

| Milestone | Needed beyond Debian packages |
|---|---|
| 1. Boots with SSH | Kernel and boot image; fstab and partition symlinks (`partition-links`); `mount-data` with `user-data-locker` for the encrypted `/data` (or a temporary tmpfs `/data`); the root SSH key |
| 2. Wi-Fi | `wlan.ko`; `wcnss_wlan` setup; `/persist` (`setup-persist`); connman and wpa_supplicant config from `ankiwifi`. WireOS pins wpa_supplicant 2.6 and connman 1.36 because newer versions break with this Wi-Fi driver (SAE). Debian ships newer, so expect trouble here |
| 3. Clean init | `ankiinit`, `leprop-service`, `logd`, `fake-hwclock`, `rampost` (body board init and firmware update) |
| 4. `vic-robot` talks to the body | The above, plus `liblog`/`libcutils`, `libpvictor`, and a victor build that runs on the chosen glibc. The spine is a plain UART (`/dev/ttyHS0`), so the kernel is the only other dependency |

## Things to weigh before Step 2

- **Fork drift.** `lordbagel42/wire-os` currently matches upstream exactly. A Debian base replaces upstream's whole OS layer, so later upstream OS fixes would need porting by hand. Victor would still merge cleanly.
- **The Wi-Fi pins are a known trap** (wpa_supplicant 2.6, connman 1.36). Debian's versions are the ones WireOS's maintainer gave up on.
- **A cheaper fix for build time exists.** A shared BitBake sstate and downloads mirror (for example on R2, through `SSTATE_MIRRORS` and `PREMIRRORS`) turns most rebuilds into minutes without changing the OS. It doesn't make a first cold build smaller.
