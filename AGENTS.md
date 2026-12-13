# Vector workspace

This repository holds raygen's work on an Anki Vector robot. The main content is the `wire-os/` submodule: WireOS, a custom firmware for Vector built on Anki's leaked official firmware. It points at the fork `lordbagel42/wire-os`, which tracks upstream `os-vector/wire-os` (maintained by Kerigan Creighton, also called Wire or kercre123).

Read the doc that matches your task before you change anything:

- [docs/overview.md](docs/overview.md): what runs on the robot, how the repositories fit together, and where code lives.
- [docs/building.md](docs/building.md): building the full OS image and OTA with Yocto, and building and deploying only the robot software.
- [docs/victor.md](docs/victor.md): the robot software (`wire-os-victor`): processes, IPC, CLAD and protobuf messages, behaviors, and resources.
- [docs/services.md](docs/services.md): the smaller WireOS components (`wired`, `vic-cloudless`, `purplpkg`, other `anki/*` programs) and the Qualcomm BSP directories.
- [docs/robot.md](docs/robot.md): working on a live robot: SSH, ports, filesystem, logs, helper commands, and recovery.
- [docs/debian-migration/findings.md](docs/debian-migration/findings.md): what replacing Yocto with a Debian rootfs would take, from a survey of a real WireOS image.
- [docs/buildroot-port/plan.md](docs/buildroot-port/plan.md): the in-progress port of WireOS from Yocto to Buildroot (`buildroot/`), with area ownership and conventions. Read it before touching `buildroot/`.

## Checking out

`wire-os` has nested submodules, and `wire-os/anki/victor` has another (`EXTERNALS`, large audio and animation assets). Fetch only what the task needs:

```sh
git submodule update --init wire-os
cd wire-os
git submodule update --init --depth 1 anki/victor anki/wired anki/vic-cloudless external/purplpkg   # source to read or edit (~2 GB)
git submodule update --init anki/victor/EXTERNALS                                                    # only to build victor
git submodule update --init poky/bitbake poky/openembedded-core poky/meta-openembedded               # only to build the OS image
```

The nested submodules point at upstream repositories (`os-vector/wire-os-victor`, `os-vector/wired`, `kercre123/vic-cloudless`, `purpl-org/purplpkg`), not at raygen's forks. To commit a change to one of them, fork it under `lordbagel42`, push there, and change the URL in `wire-os/.gitmodules`. Ask before creating forks or pushing.

## Rules for agents

- Most robot work belongs in `wire-os/anki/victor`. It builds and deploys on its own to a robot that already runs a matching WireOS; a full OS build needs a large Linux x86_64 build machine and is rarely needed. See [docs/building.md](docs/building.md).
- An orb has no robot and cannot run a full Yocto build (it needs about 100–200 GB of disk and 1–3 hours). Say which checks you could not run.
- Several private keys and passwords are committed in these repositories: the global robot SSH key, the OTA and boot signing keys under `wire-os/ota/`, and an old credential in `anki/victor/DEPS`. Never print them, copy them into new files, or paste them into docs, threads, or logs. Refer to them by path.
- Deploying to a robot, rebooting it, installing an OTA, and running `build/upload.sh` all change state outside this workspace. Ask before doing any of them.
- The upstream README files are partly out of date. Where they disagree with the scripts, these docs record what the scripts actually do; trust the scripts.
- Keep these docs current. When you learn something that would have saved you time, add it to the matching file in `docs/`, and fix any statement here that turns out to be wrong.
