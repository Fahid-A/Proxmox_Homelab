# 2. Running a laptop as a server

## What I did
I configured the laptop to run headless with the lid closed, added hardware
monitoring, protected the battery from constant full charge, and wrote a script
that shuts the server down cleanly during a long power cut.

| Change | How |
| --- | --- |
| Keep running with the lid closed | systemd-logind drop-in file ([lid.conf](../configs/lid.conf)) |
| Temperature and resource monitoring | `lm-sensors` and `htop` |
| Battery health | BIOS custom charge limits: start at 50%, stop at 75% |
| Power-cut protection | [battery-guard.sh](../scripts/battery-guard.sh), run every minute by cron |

## Why
A laptop isn't designed to be a server. By default it sleeps when the lid closes,
gives no easy view of temperatures, keeps its battery at 100% on the charger
(which shortens its life), and would cut out abruptly when the battery runs flat
during a power cut. An abrupt power loss can corrupt VM disks, so the guard script
shuts everything down properly at 15%.

## Result
<p align="center">
  <img src="../images/p03-lid-config.jpg" width="700" alt="Lid switch configuration"><br>
  <em>Effective logind settings: All three lid actions set to ignore.</em>
</p>
<br>

<p align="center">
  <img src="../images/p03-sensors.jpg" width="700" alt="Sensor readings"><br>
  <em>Idle temperatures with the lid closed.</em>
</p>
<br>

| Sensor | Idle reading | Limit |
| --- | --- | --- |
| CPU package | 38–43 °C | 100 °C |
| NVMe SSD | 26 °C | 82 °C |
| Fan | 0 RPM (stops when cool) | 4900 RPM |

<p align="center">
  <img src="../images/p03-battery-status.jpg" width="700" alt="Battery status"><br>
  <em>Battery held below 75% and not charging, as set by the BIOS limit.</em>
</p>
<br>

<p align="center">
  <img src="../images/p03-battery-guard-checks.jpg" width="700" alt="Battery guard checks"><br>
  <em>Battery guard installed and executable, syntax-checked, tested safely on mains power (no action taken), and scheduled every minute by cron.</em>
</p>
<br>

## Problems and fixes

### Problem 1: Pasted commands failing in the browser shell
**What happened:** Multi-line pastes into the Proxmox web shell failed on the first
and last lines with errors such as `$'\E[200~sed': command not found`.
**Cause:** Bracketed paste mode wraps pasted text in hidden escape characters
(`^[[200~` and `~`), which ended up inside the commands.
**Fix:** Turned it off with `set enable-bracketed-paste off` in `~/.inputrc`, and
used SSH from my main laptop for longer sessions.
**Learned:** When a command fails with strange characters, check how the text was
entered before checking the command itself.

### Problem 2: Choosing where to change the lid setting
**What happened:** My first attempt edited `/etc/systemd/logind.conf` directly with `sed`.
**Cause:** Editing the main config file works, but package updates can overwrite it.
**Fix:** Moved the settings into a drop-in file in `/etc/systemd/logind.conf.d/`,
which overrides the defaults and survives updates. I confirmed the result with
`systemd-analyze cat-config`.
**Learned:** Drop-in files are the standard way to customise systemd services safely.

### Problem 3: Battery stayed at 100%
**What happened:** With "Primarily AC Use" set, the battery still showed 100%.
**Cause:** That setting only stops further charging. It never drains a battery that's
already full.
**Fix:** Switched to custom limits (50–75%) and ran it on battery down to 80% once.
**Learned:** Charge limits control charging, not discharging.