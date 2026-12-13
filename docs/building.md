# Building WireOS

There are two builds. **The victor build** compiles only the robot software in `wire-os/anki/victor` and copies it into `/anki` on a live robot; use it for nearly all work. **The full OS build** runs Yocto to produce an OTA with a new kernel and root filesystem; use it only for changes outside `/anki` (OS packages, systemd units, kernel, `wired`, `purplpkg`, the Yocto layers) or to make a release.

Nothing here has been run from this repository yet. The steps come from reading the scripts at the pinned commits.

## Victor build (robot software only)

Run these from `wire-os/anki/victor`. The build needs the `EXTERNALS` submodule (`git submodule update --init EXTERNALS`); `build-victor.sh` stops if `EXTERNALS/victor-audio-assets` is missing.

| Host | Prerequisites | Build | Deploy |
|---|---|---|---|
| Linux x86_64 or arm64, Docker | Docker, git; user in the `docker` group; not root | `./build/build-v.sh` | `./build/deploy-v.sh` |
| Linux, bare metal | glibc ≥ 2.35; `git wget curl openssl ninja-build gcc g++ pkg-config ccache` | `source setenv.sh && vbuild` | `vdeploy` |
| macOS, Apple silicon only | `brew install ccache gcc ninja pkg-config upx wget` | `./build/build-v.sh` (runs natively) | `./build/deploy-v.sh` |

`setenv.sh` also defines `vbd` (build and deploy), `vclean`, `victor_start`, `victor_stop`, `victor_restart`, `stage`, and `wbtrace`. Clean everything with `./build/clean.sh`.

### What the build does

1. `project/victor/scripts/victor_build_release.sh` calls `project/victor/build-victor.sh -c Release` with release defines. Other variants exist (`victor_build_{debug,shipping,oskr,userdev,...}.sh`).
2. `build-victor.sh` downloads its own tools into `~/.anki/` (in Docker, `./anki-deps/` is mounted there): the `vicos-sdk` Clang toolchain (version in `project/VICOS_SDK_VERSION`, currently 6.1.0-r09, from the os-vector/wire-os-externals GitHub releases, for amd64-linux, arm64-linux, and arm64-macos only), CMake 3.30.4, Go 1.24.4, protoc 31.1, and UPX. Override paths with `VICOS_SDK`, `GO_EXE`, `UPX_EXE`, or `PROTOC_EXE`.
3. It extracts sound and animation assets from `EXTERNALS` (skip with `-m`).
4. It turns each `BUILD.in` file into a source list under `generated/cmake/*.lst`, so new `.cpp` files under a listed glob are picked up without editing CMake.
5. CMake and Ninja build into `_build/vicos/Release/`, using `cmake/vicos.oelinux.toolchain.cmake` (Clang, armv7-a, hard-float, `-Werror`, ccache, rpath `/anki/lib`).
6. The build writes `compile_commands.json` and `.clangd` at the repository root for editor tooling.

Useful `build-victor.sh` flags: `-c Debug|Release`, `-f` (reconfigure), `-t <target>` (one target), `-T` (list targets), `-D NAME=VALUE` (CMake define; `ANKI_*` become C++ defines).

### What a deploy does

The robot address comes from `ANKI_ROBOT_HOST`, or `robot_ip.txt` at the victor root; the scripts prompt for it if neither exists. You can read the IP on the robot's CCIS screen: on the charger, double-press the backpack button, then raise and lower the lift. The scripts connect as `root` using `robot_sshkey` (load it with `ssh-add robot_sshkey`) with `-o PubkeyAcceptedKeyTypes=+ssh-rsa`.

`vdeploy` runs `victor_stop.sh`, `stage.sh`, `deploy.sh`, and `victor_restart.sh`, all under `project/victor/scripts/`. `deploy.sh`:

1. Remounts `/` read-write.
2. Compares the robot's `/etc/victor-compat-version` with the build's. They must match; `-i` overrides this, and the Anki authors warn against it. If they differ, update the robot to a newer WireOS OTA or update the victor checkout.
3. Stops `anki-robot.target` and starts `rsyncd` on the robot.
4. Runs `rsync --delete` from `_build/staging/Release/anki/` to `rsync://<robot>:1873/anki_root/`, which replaces `/anki`.
5. Remounts `/` read-only.

### Simulator

`./sim.sh` (Linux x86_64) builds a simulator flavor, downloads Webots R2021b and the latest dev OTA, and runs the robot processes in a qemu-user chroot of that OS image. `./sim.sh -cozmo` drives a real Cozmo as the body. See the victor README.

## Full OS build (Yocto)

Run from `wire-os/`. It needs all submodules, including `poky/*`. The minimum machine is 4 cores, 8 GB RAM, and 100 GB free disk, which takes up to about 3 hours; 8+ cores, 16+ GB, and 200 GB takes about 30 minutes. Docker builds work only on x86_64; arm64 must use `-nd`. Asahi Linux fails at the final qemu-arm step.

```sh
./build/build.sh -bt dev -v <N>          # Docker
./build/build.sh -nd -bt dev -v <N>      # bare metal
```

### `build.sh` flags

| Flag | Meaning |
|---|---|
| `-bt dev\|devcloudless\|oskr\|prod` | Required. `dev` is the usual choice. `devcloudless` swaps `vic-cloud` for `vic-cloudless`. `oskr` and `prod` are for robots unlocked with those keys |
| `-v <N>` | Required build increment |
| `-bp <password>` | Boot key password. Required and checked for `oskr` and `prod`; ignored for dev |
| `-s -op <password>` | Sign the OTA manifest with `ota/ota_prod.key` |
| `-au` | Build an auto-updating OTA (maintainer releases; asks "Are you Wire?") |
| `-nd` | Bare metal instead of Docker |
| `-ui <ui>` | BitBake UI: knotty (default), ncurses, taskexp, taskexp_ncurses, teamcity |

### Output

**The OTA is `wire-os/_build/vicos-3.0.2.<N>d.ota`** for dev and devcloudless builds, `vicos-3.0.2.<N>oskr.ota` for oskr, and `vicos-3.0.2.<N>.ota` for prod. The README's `3.0.1.<N>.ota` name is out of date. The version comes from `ANKI_VERSION`.

### What the build does

1. `build.sh` checks the submodules and that both `VICTOR_COMPAT_VERSION` files match. It creates `build/{cache,gocache,usercache}` and `anki-deps/`, and deletes the old system image so it is regenerated.
2. Unless `-nd` is set, it builds the Docker image `vic-yocto-builder-7` from `build/Dockerfile` (Debian bookworm) once, then runs the build inside it with the repository mounted at the same absolute path and `anki-deps/` mounted as `~/.anki`.
3. It sources `poky/build/conf/set_bb_env.sh` (which regenerates `bblayers.conf` with `get_bblayers.py`), writes N to `poky/build/anki-build-version`, and runs `build-<type>`. That sets `MACHINE=apq8009-robot`, `DISTRO=msm-perf` (or `msm-user` for prod), and runs `bitbake machine-robot-image`.
4. In `ota/`, it signs the boot image (`make devsign|oskrsign|prodsign`) and then builds the OTA (`ANKIDEV=1 make`, or 0 for prod).

For a manual BitBake shell, `source build/set.sh`. To force a recipe to rebuild, `./build/clean.sh [-nd] <recipe>...`. The README recommends a full clean between builds because the layers track moving upstream branches: `sudo rm -rf poky/build/tmp-glibc poky/build/cache poky/build/sstate-cache poky/build/downloads`.

### Yocto layers

All WireOS layers live in `wire-os/poky/victor/`:

| Layer | Priority | Holds |
|---|---|---|
| `meta-anki` | 12 | Recipes for victor, `wired`, the `vic-*` systemd units, versioning, and WireOS helpers (`recipes-helpful/wireutils`) |
| `meta-qcom` | 10 | Machine (`conf/machine/apq8009-robot.conf`) and distros, the kernel, image classes, the image recipe |
| `meta-vicos-mods` | 7 | bbappends to upstream recipes; boot image signing |
| `meta-vicos` | 6 | OS recipes: systemd 257.8, connman, wpa_supplicant 2.6, update-engine, `extra-conf` (system units and init scripts), `purplpkg` |
| `meta-qcom-prop` | 6 | Qualcomm proprietary HALs, mostly installed from `prebuilt_HY11/` |

The image is `meta-qcom/recipes-products/images/machine-robot-image.bb`. Each of `meta-anki`, `meta-vicos-mods`, and `meta-vicos` extends it with a bbappend that pulls in its own package list. `apq8009-base-image.inc` (`do_makesystem`) builds an 800 MiB ext4 system image, appends a dm-verity hash tree (enforced only on prod), and runs `mkbootimg`.

### How the robot software gets into the image

`meta-anki/recipes/anki-robot/victor.bb` builds `anki/victor` in place (`externalsrc`). **It does not use the Yocto toolchain.** It strips the Yocto environment and runs victor's own build script (`victor_build_release.sh` for dev, `victor_build_oskr.sh` for oskr, `victor_build_shipping.sh` for prod), then installs the output to `/anki` with `install.sh`. The `vic-*.bb` recipes beside it only install systemd unit files from `anki-robot/files/`.

| Source | Recipe | Installs |
|---|---|---|
| `anki/victor` | `meta-anki/recipes/anki-robot/victor.bb` | `/anki/{bin,lib,etc,data}` |
| `anki/vic-cloudless` | `meta-anki/recipes/anki-robot/vic-cloudless.bb` | Replaces `vic-cloud` when `CLOUDLESS=1` |
| `anki/wired` | `meta-anki/recipes/wired/wired.bb` | `/usr/bin/wired`, `/etc/wired/webroot`, `wired.service` |
| `external/purplpkg` | `meta-vicos/recipes-extended/purplpkg/purplpkg_git.bb` | `/usr/sbin/purplpkg` |
| `anki/rampost`, `user-data-locker`, `vic-christen` | `meta-vicos/recipes-*/<name>/` | `/usr/bin/<name>` |
| `anki/fault-code`, `rebooter`, `anki-crash-log` | `meta-anki/recipes/<name>/` | scripts and units |
| os-vector/libpvictor (fetched by git) | `meta-anki/recipes/libpvictor/libpvictor.bb` | `libpvictor`, `voff` |

`anki/anki-ble` has no recipe; the image ships a prebuilt `ankibluetoothd`.

### Kernel

The source is `kernel/msm-4.9`, built by `meta-qcom/recipes-kernel/linux-msm/linux-msm_4.9.bb` with the Yocto cross compiler. **The config that is actually used is `meta-qcom/recipes-kernel/linux-msm/linux-msm-4.9/apq8009-robot/defconfig`**, a full `.config`. The machine file names `msm8909_defconfig`, but that setting is never applied. The device tree is `arch/arm64/boot/dts/qcom/apq8009-robot-anki-vector.dts`, appended to the 32-bit `zImage`.

### OTA format

`ota/Makefile` packs a tar named `vicos-<os-version>.ota` containing:

- `manifest.ini`, with `[META]` (version, `ankidev`), `[BOOT]`, and `[SYSTEM]` sections holding sizes and SHA-256 hashes.
- `apq8009-robot-boot.img.gz` and `apq8009-robot-sysfs.img.gz`, each gzipped and then encrypted with AES-256-CTR using the password in `ota/ota_test.pass`.
- `manifest.sha256`, only when built with `-s`.

The boot image carries an RSA signature padded to 2048 bytes: `ota/vble-qti.key` for dev, `qtioskrpri.encrypted.key` for oskr, `qtipri.encrypted.key` for prod. The robot's bootloader only accepts the key that matches how it was unlocked.

On the robot, `update-engine` (`anki/victor/platform/update-engine/update-engine.cpp`) decrypts each image with `/anki/etc/ota.pas`, writes it to the inactive A/B slot (`boot_a|b`, `system_a|b`), and switches slots with `bootctl-anki`. **It ignores `manifest.sha256`**, so it does not verify signatures.

### Versions

`meta-anki/recipes/anki-robot/anki-version.bb` reads `ANKI_VERSION`, `VICTOR_COMPAT_VERSION`, and `poky/build/anki-build-version`. It writes `/etc/os-version` (`3.0.2.<N>` plus `d`, `oskr`, or nothing), `/etc/os-version-code`, and `/etc/victor-compat-version`.

## Installing an OTA

- Recovery mode: hold the backpack button for 15 seconds while the robot is on the charger, then use https://websetup.froggitti.net (Custom Firmware, WireOS).
- On a dev build over SSH: `update-os [lkg|latest|<version>|<url>]`.
- The latest prebuilt dev OTA is at http://ota.pvic.xyz/vic/latest/dev.ota.

Installing an OTA reboots the robot and changes its state. Ask the user first.

## Known broken or stale scripts

- `build/run.sh` and `build/shell.sh` call `build/deps.sh`, which does not exist. They print an error and continue.
- `update-things.sh` runs `git pull origin main` in each Anki submodule with no error handling and leaves the superproject pointing at new commits.
- `anki/victor/.github/workflows/make_victor.yml` calls scripts that no longer exist.
- `anki/wired/build.sh` expects a `vector-gobot` directory that does not exist; the Yocto recipe uses its `Makefile` instead.
- `build/upload.sh` is the maintainer's release script. It copies dev and oskr OTAs to `/wire/otas/` on a server. Do not run it.
