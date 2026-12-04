#!/bin/sh
# battery-guard.sh
# Shuts the Proxmox host down cleanly if it is running on battery at 15% or less,
# so a long power cut can't kill VMs mid-write.
# Scheduled every minute by /etc/cron.d/battery-guard.
# Proxmox gracefully shuts down running VMs before powering off.
STATUS=$(cat /sys/class/power_supply/BAT0/status)
CAP=$(cat /sys/class/power_supply/BAT0/capacity)
if [ "$STATUS" = "Discharging" ] && [ "$CAP" -le 15 ]; then
  logger "battery-guard: on battery at ${CAP}%, shutting down"
  /sbin/shutdown -h now
fi
