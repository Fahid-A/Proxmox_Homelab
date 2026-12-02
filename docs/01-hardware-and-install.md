# 1. Hardware and installation

## What I did
I repurposed a Dell Vostro 5490 laptop as a dedicated virtualisation server by
installing Proxmox VE 9.3 on it. Every lab machine in my security projects runs as
a virtual machine on this server, managed from my main laptop's browser.

| Component | Spec |
| --- | --- |
| Laptop | Dell Vostro 5490 |
| CPU | Intel Core i7-10510U (4 cores / 8 threads) |
| RAM | 16 GB (15.3 GB usable) |
| Storage | 512 GB NVMe SSD |
| Network | Realtek wired Ethernet (used); Intel Wi-Fi (not used) |

### BIOS configuration
| Setting | Value | Reason |
| --- | --- | --- |
| Intel Virtualization Technology | On | Required to run VMs at near-native speed |
| VT for Direct I/O | On | Allows VMs more direct hardware access |
| SATA/NVMe Operation | AHCI | Dell's default "RAID On" mode hides the SSD from Linux |
| Battery Charge Configuration | Custom (50–75%) | Stops the battery sitting at 100%, which degrades it |
| AC Behavior | Wake on AC | Powers back on automatically after a power cut |

### Installation choices
| Choice | Value | Reason |
| --- | --- | --- |
| Filesystem | ext4 | ZFS uses a lot of RAM for caching, which I need for VMs; with one disk I'd gain little from it |
| Management interface | nic0 (wired) | Proxmox networking is built for wired connections |
| IP address | 192.168.1.201/24 (static) | A server needs a fixed address; chosen outside the router's DHCP range to avoid conflicts |
| Gateway / DNS | 192.168.1.1 | My home router |

I verified the ISO's SHA256 checksum before writing it to USB with Rufus in DD mode,
and after installing I switched to the free no-subscription update repository and
fully updated the system (`pve-manager/9.3.1`).

## Why
A dedicated hypervisor keeps my labs running independently of my main laptop, lets me
snapshot and roll back any machine, and lets me build properly isolated networks so
attack traffic can't reach my home network. Running and maintaining my own Proxmox
server is also practical infrastructure experience.

## Result
![Disk layout](../images/p02-lsblk.jpg)

*⤷ext4 root filesystem, swap, and an LVM thin pool (pve-data) that stores VM disks.*


![Proxmox summary](../images/p02-datacenter-summary.jpg)

*⤷Running Proxmox VE 9.3.1 with UEFI Secure Boot enabled.*


![pveversion](../images/p02-pveversion.jpg)

*⤷Fully updated after switching repositories.*


![Repositories](../images/p02-repositories.jpg)

*⤷Enterprise repositories disabled and the free no-subscription repository enabled. The warning is expected: it's intended for non-production use, which suits a home lab.*


## Problems and fixes

### Problem 1: Windows boot loop after changing storage mode
**What happened:** After switching the BIOS storage mode from "RAID On" to AHCI, the
laptop booted the old Windows install instead of the USB stick and crashed with
INACCESSIBLE_BOOT_DEVICE, then looped into the Windows recovery screen.
**Cause:** Windows was installed with Intel's RAID storage driver and can't start when
the controller mode changes. I also missed the short F12 boot-menu window.
**Fix:** Used "Use a device" on the recovery screen to boot the USB stick, and pressed
F12 immediately at power-on on later attempts.
**Learned:** Change the storage mode only when you're ready to replace the OS, and
expect the existing OS to break.

### Problem 2: Installer pre-filled IPv6 settings
**What happened:** The network screen auto-filled IPv6 addresses from my router.
**Cause:** My ISP's router hands out IPv6 alongside IPv4, and the installer picked it up.
**Fix:** Replaced all four fields with IPv4 values, after confirming my network range
with `ipconfig` on my main laptop.
**Learned:** Always check the auto-detected network settings, and know your own
network's addressing before installing a server.

![Network config](../images/p02-network-interfaces.jpg)

*⤷The final configuration: static IPv4 on the vmbr0 bridge, attached to the wired NIC (nic0).*