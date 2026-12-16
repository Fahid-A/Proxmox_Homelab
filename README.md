# Proxmox Home Lab

> Status: in progress

A self-hosted Proxmox VE server on a repurposed Dell Vostro 5490, hardened and
segmented to host my security labs:
[Home SIEM Lab](#) and
[OT/ICS Lab](#)
(Links added as each is completed)


## Goal
Turn a spare laptop into a reliable, secure virtualisation server that runs
isolated attack-and-defence labs, managed entirely from my main laptop.

## Planned scope
- [X] Complete -  Hardware prep, BIOS configuration and Proxmox install
- [X] Complete - Run headless as a server (lid, monitoring, power-cut protection)
- [X] Complete - Host hardening (2FA, key-only SSH, no exposed ports)
- [X] Complete - Isolated lab networks and standard VM settings
- [X] Complete - Lab management script for switching between labs
- [X] Complete - Secure remote access

## Hardware
| Component | Spec |
| --- | --- |
| Laptop | Dell Vostro 5490 |
| CPU | Intel Core i7-10510U (4 cores / 8 threads) |
| RAM | 16 GB |
| Storage | 512 GB NVMe SSD |

## Tools
Proxmox VE 9, Debian Linux, Bash, systemd, cron

## Documentation
1. [Hardware and Installation](docs/01-hardware-and-install.md)
2. [Running a Laptop as a Server](docs/02-server-config.md)
3. [Host Hardening](docs/03-hardening.md)
4. [Lab Networks and VM Standards](docs/04-networking-and-vms.md)
5. [Lab management](docs/05-lab-management.md)
6. [Remote access](docs/06-remote-access.md)

*Links are added as each section is written.*