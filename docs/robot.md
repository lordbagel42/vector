# Working on a live robot

These facts come from the WireOS source. Anything that changes the robot, such as deploying, rebooting, installing an OTA, or wiping data, needs the user's approval first.

## Connecting

- **Find the IP** on the CCIS screen: with the robot on the charger, double-press the backpack button, then raise and lower the lift.
- **SSH** as `root` with key-only login: `ssh -i <key> -o PubkeyAcceptedKeyTypes=+ssh-rsa root@<ip>`. Every WireOS robot accepts the same global key. Copies are committed at `wire-os/anki/vic-cloudless/ssh_root_key` and `wire-os/external/purplpkg/go/ssh_root_key`; victor's deploy scripts use `wire-os/anki/victor/robot_sshkey`. Refer to these by path and never print them.
- The robot's hostname is its name, for example `Vector-X1Y2`, and it advertises over mDNS.

## Ports

| Port | Service |
|---|---|
| 22 | SSH |
| 443 | SDK gateway inside `vic-cloud` (gRPC and REST) |
| 8080 | `wired` settings UI |
| 8888 | `vic-engine` dev web server: `webViz.html`, console variables and functions (`/consolefunccall`), `demo.html` (rainbow eyes) |
| 8889 | `vic-anim` dev web server |
| 1873 | `rsyncd`, started during victor deploys |
| 5555 | adb over TCP |
| 24024–24026 | Wwise audio profiler |

## Filesystem

| Path | Contents |
|---|---|
| `/` | Read-only root filesystem. Run `mrw` (`mount -o rw,remount /`) before writing |
| `/anki` | Robot software: `bin/`, `lib/`, `etc/` (env files, versions, `ota.pas`), `data/assets/cozmo_resources/` |
| `/data` | Encrypted user data, writable, survives OTAs |
| `/data/data/com.anki.victor/persistent/` | Robot state: onboarding, token, Picovoice wake word files |
| `/data/wired/mods/` | `wired` state |
| `/data/purplpkg/` | Packages installed with `purplpkg` |
| `/factory` | Read-only factory partition (`oem`): cloud certificates, robot name |
| `/persist`, `/firmware` | Wi-Fi calibration; modem and DSP firmware |
| `/etc/os-version`, `/etc/victor-compat-version` | Installed OS version and compatibility number |

Boot and system partitions are A/B (`boot_a|b`, `system_a|b` under `/dev/block/bootdevice/by-name/`). The `switchboard` partition holds the robot name and the data-encryption passphrase; `emr` holds factory calibration. Never write to these partitions.

## Services

The Anki processes are under `anki-robot.target`. `systemctl stop anki-robot.target` stops them (the shell aliases `stop_robot` and `start_robot` do the same). Each unit runs `/anki/bin/vic-*` with `/anki/etc/vic-*.env`. `wired` runs separately under `multi-user.target`.

## Logs

Everything goes to `/var/log/messages`; services log through `logwrapper`. Use `vmesg <pattern>` to search it and `vmesg -t <pattern>` to follow it. Fault reports are in `/data/fault-reports`. victor has helper scripts in `project/victor/scripts/` (`victor_log.sh`, `victor-show-*.py`, `backtracewatcher.py`) for logs, tombstones, and minidumps.

## Helper commands

These are installed by `wire-os/poky/victor/meta-anki/recipes-helpful/wireutils/` and the aliases in `meta-qcom/recipes-core/base-files/base-files-3.0.14/profile`:

| Command | Effect |
|---|---|
| `ddn on\|off` | DevDoNothing mode: the robot stands still until shaken |
| `reonboard` | Return to onboarding without wiping user data |
| `vmesg [-c\|-t] <grep args>` | Read or follow `/var/log/messages` |
| `temper` | CPU temperature |
| `voff` | Power off (`shutdown` reboots instead), then close the SSH session |
| `mrw` | Remount `/` read-write |
| `recovery` | Reboot into recovery |
| `update-os [lkg\|latest\|<version>\|<url>]` | Install an OTA (dev builds only) |
| `purplpkg` / `ppkg` | Package manager |

## Recovery and updates

Recovery mode: hold the backpack button for 15 seconds while on the charger, then flash from https://websetup.froggitti.net (Custom Firmware, WireOS). A robot that boots into recovery shows two blue backpack lights.

Self-built images opt out of auto-update (`/etc/do-not-auto-update`); a user can also opt out with `/data/data/user-do-not-auto-update` (the `wired` AutoUpdate toggle). `update-engine` checks hourly, and `rebooter` reboots between 1 and 5 AM to apply a pending update.

## External services WireOS uses

`ota.pvic.xyz` (OTAs), `pvic.xyz:8079` (custom wake word models), `skittle.dev` and `froggitti.net` (purplpkg mirrors and setup site), Nominatim and Open-Meteo (weather in `vic-cloudless`). The robot also talks to the configured voice server (Anki, DDL, or a wire-pod server) through `vic-cloud`.
