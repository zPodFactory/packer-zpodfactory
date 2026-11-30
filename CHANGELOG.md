# Changelog

Notable changes to the zPodFactory appliance, newest first. Format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/). There is a single appliance, rebuilt
regularly, so sections are dated rather than versioned: changes land under `[Unreleased]` as
they are made, and when an OVA is published that section becomes its date (`## 2026-10-10`)
with a fresh `[Unreleased]` above it.

Entries describe what changed for the person deploying the appliance: first-boot behaviour, OVF
properties, services, tools added or removed, disk layout. What the appliance then installs
(zPodFactory itself) is pulled from the `zpodcore` repository at first boot and has its own
history there. The commit history has the reasoning.

## [Unreleased]

### Changed
- Built on **Debian 13.8** (trixie), from 13.7, to pick up the latest point-release fixes.
- **Newer tools replace dated ones**, as on the zBox: `lnav` (already installed) covers `ccze`
  and `colortail`, `delta` replaces `colordiff` and is the git pager for every user, `xh`
  replaces `httpie` (`http` is an alias for it), `netcat-openbsd` replaces `netcat-traditional`,
  and `tree` is now `eza --tree`. `diff` is GNU diff with `--color=auto`.
- **Shells start faster.** `.zshrc` no longer runs a second, uncached `compinit` on every shell
  (its cache check used macOS `stat` syntax).
- zoxide and atuin come from Debian packages instead of curl installers, catppuccin/tmux is
  2.3.2 (was 2.1.3), and the unused tmux plugin manager (tpm) is gone.
- **Charm apt repository is preconfigured**, as on the zBox: `apt install glow` (or `gum`,
  `vhs`, `freeze`, `mods`, ...) works out of the box; nothing from it is installed by default.
- `speedometer`, `bridge-utils` and `mise` are no longer installed (nothing on the appliance
  uses them). The mise apt repository stays configured, so `apt install mise` still works.
- New shell aliases: `ssh-forget <host>` (drop a host's saved SSH keys) and `ports`
  (`ss -tulpn`).
- First boot fetches `zpodfactory-stack.sh` from the zpodcore branch set in the OVF
  `guestinfo.git_branch` (was always `main`), falling back to `main` when that branch has none,
  so a branch deployment runs that branch's stack script. `/etc/zpodfactory-stack.version` now
  records the branch it came from.
- The bundled `zpodfactory-stack.sh` matches `zpodcore` 0.99.0, so an offline first boot behaves
  like an online one: zpodweb is cloned from the OVF `guestinfo.git_branch` (falling back to
  `main` when zpodweb has no such branch), host status reporting for zpodweb is set up, and
  zpod-vcf-deployer no longer logs a missing Docker Compose file.
- The bundled `zpodfactory-stack.sh` enables `zcore-13.7` (was 13.5), matching `zpodcore`, so
  an offline first boot deploys the same zcore as an online one.
- **NTP is served by chrony instead of openntpd**, like the other zPodFactory appliances. It
  syncs within seconds of first boot (openntpd took several minutes), copes better with VM
  clock jumps, and keeps serving the zPods from its local clock if upstream is unreachable.
  Same upstream (`debian.pool.ntp.org`); it now answers on every interface, not only the
  appliance IP. Check it with `chronyc tracking` and `chronyc sources`.

### Fixed
- **syslog-ng runs at boot.** Debian 13's `syslog-ng-core` package registers only its sysvinit
  script and never enables the systemd unit, so the appliance came up with the unit
  `disabled` and no `/var/log/syslog`. The system script now enables it explicitly.
- A fresh appliance's `/var/log/syslog` and journal no longer start with entries from the build
  VM: the cleanup script stops syslog-ng and moves journald off `/var/log` before it deletes the
  log files.
- First boot on a disk left at the OVA's default size logs `Disk size unchanged, skipping
  extend.` instead of `Failed to extend partition 2 on /dev/sda. Exiting...`, which read like an
  error although there was simply nothing to grow.

## 2026-09-24

### Added
- First boot is split in two. `zpodfactory-init.sh` is bundled in the OVA and does the day-zero
  OS bootstrap: OVF properties, hostname, network, dnsmasq, NTP, storage, credentials, internet
  check. Once the internet is reachable it fetches the current `zpodfactory-stack.sh` from
  `zpodcore` (`appliance/bootstrap/`), installs it over `/sbin/zpodfactory-stack.sh` only when
  the sha256 differs, and hands over to it for the stack deployment. Any fetch, syntax or copy
  failure keeps the bundled copy, so a fresh OVA still deploys offline from GitHub.
- `/etc/zpodfactory-stack.locked` pins one stack version per deployment attempt, so `--resume`
  never mixes two versions; `/etc/zpodfactory-stack.version` records which one ran.

### Changed
- Built on **Debian 13.7** (trixie), from 13.5.
- First-boot log lines for the stack fetch and lock are shorter.
