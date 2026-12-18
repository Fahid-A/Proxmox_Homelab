# Proxmox Home Lab

> Status: complete

A repurposed Dell Vostro 5490 laptop running Proxmox VE as a hardened, segmented
virtualisation server. It hosts my security labs on isolated networks and is
managed entirely from my main laptop, at home or remotely.

<p align="center">
  <img src="images/p05-network-diagram.jpg" width="600" alt="Network diagram">
</p>

## Hardware
| Component | Spec |
| --- | --- |
| Laptop | Dell Vostro 5490 |
| CPU | Intel Core i7-10510U (4 cores / 8 threads) |
| RAM | 16 GB (15.3 GB usable) |
| Storage | 512 GB NVMe SSD |
| Hypervisor | Proxmox VE 9.3 (Debian 13) |

## What I built
| Area | Summary | Write-up |
| --- | --- | --- |
| Installation | BIOS configuration, ext4 install, static IP, no-subscription updates | [1. Hardware and installation](docs/01-hardware-and-install.md) |
| Server config | Runs headless with the lid closed, temperature monitoring, battery charge limits, safe shutdown during power cuts | [2. Running a laptop as a server](docs/02-server-config.md) |
| Hardening | TOTP 2FA, key-only SSH, no port forwarding | [3. Host hardening](docs/03-hardening.md) |
| Networking | Three isolated lab bridges with no route out, standard VM settings, snapshot routine | [4. Lab networks and VM standards](docs/04-networking-and-vms.md) |
| Lab management | VM ID scheme, resource pools, a script to switch labs on and off | [5. Lab management](docs/05-lab-management.md) |
| Remote access | Tailscale private network, nothing exposed to the internet | [6. Remote access](docs/06-remote-access.md) |

## Security summary
- Web interface protected by a password and TOTP two-factor authentication
- SSH accepts Ed25519 keys only, with password login disabled
- No ports forwarded on the home router
- Remote access only through Tailscale, tied to a GitHub account with 2FA
- Lab networks have no physical port and no IP, so attack traffic can't leave the server

## Problems I solved
- Windows boot loop after switching the storage controller to AHCI
- Installer pre-filling IPv6 settings instead of the IPv4 I needed
- Bracketed paste breaking commands in the browser shell
- Battery staying at 100% despite the "Primarily AC" setting
- A forgotten SSH key passphrase, and updating every service that trusted the old key
- An ISO that downloaded as a web page, caught by checking its size and type

## Labs hosted on this server
- Home SIEM detection lab (in progress)
- OT/ICS security lab (planned)

## Repository layout
```
configs/   lid-switch config and battery-guard cron entry
docs/      step-by-step write-ups
images/    screenshots and diagrams
scripts/   battery-guard.sh and the lab management script
```

## Tools
Proxmox VE, Debian Linux, Bash, systemd, cron, OpenSSH, Tailscale, draw.io

## Documentation Links
1. [Hardware and Installation](docs/01-hardware-and-install.md)
2. [Running a Laptop as a Server](docs/02-server-config.md)
3. [Host Hardening](docs/03-hardening.md)
4. [Lab Networks and VM Standards](docs/04-networking-and-vms.md)
5. [Lab management](docs/05-lab-management.md)
6. [Remote access](docs/06-remote-access.md)
