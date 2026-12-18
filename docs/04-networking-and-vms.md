# 4. Lab networks and VM standards

## What I did
I created three isolated virtual networks for my labs, downloaded the installers onto
the server, and set standard settings and a snapshot routine for every VM.

| Bridge | Connected to | Used for |
| --- | --- | --- |
| `vmbr0` | Wired NIC, so the home network and internet | Proxmox's own connection |
| `vmnat` | NAT through Proxmox | VM internet access and dashboards (see Problem 2) |
| `vmbr1` | Nothing | SIEM lab and the OT control zone |
| `vmbr2` | Nothing | OT supervisory zone |
| `vmbr3` | Nothing | OT corporate zone |

<p align="center">
  <img src="../images/p05-network-diagram.jpg" width="700" alt="Network diagram"><br>
  <em>Only vmbr0 connects to the outside world. The lab bridges have no physical port and no IP.</em>
</p>
<br>

### Standard VM settings
| Setting | Linux VMs | Windows VM | Reason |
| --- | --- | --- | --- |
| Disk bus | VirtIO SCSI single | SATA | VirtIO is fastest on Linux; SATA needs no extra Windows drivers |
| Disk options | Discard, SSD emulation, IO thread | Discard, SSD emulation | Frees unused space on the SSD |
| CPU type | host | host | Gives VMs the real CPU's features |
| Network model | VirtIO | Intel E1000 | Same reason as the disk bus |
| QEMU guest agent | Enabled |  | Proxmox can see the VM's IP and shut it down cleanly |

Every VM is built on `vmnat` so it can download software, then moved to its lab
bridge, given a fixed lab IP and snapshotted as `clean-baseline` before any testing.
I take another snapshot before each attack so every test starts from the same state.

## Why
Isolation is what makes it safe to run attacks and scans at home. A bridge with no
physical port and no IP address has no route to my home network or the internet, so
lab traffic stays inside the server. Standard settings keep RAM and disk use
efficient, and snapshots let me reset a broken or compromised VM in seconds.

## Result
<p align="center">
  <img src="../images/p05-network-page.jpg" width="700" alt="Proxmox network page"><br>
  <em>The four bridges in Proxmox. Only vmbr0 has a physical port and an IP address.</em>
</p>
<br>

<p align="center">
  <img src="../images/p05-bridges.jpg" width="700" alt="Bridges up"><br>
  <em>All four bridges up and running.</em>
</p>
<br>

<p align="center">
  <img src="../images/p05-iso-images.jpg" width="700" alt="ISO images"><br>
  <em>Installers downloaded straight to the server's local storage.</em>
</p>
<br>

## Problems and fixes
### Problem 1: Ubuntu ISO downloaded as a web page
**What happened:** The Ubuntu Server "ISO" in Proxmox was only 77 KiB.

**Cause:** I'd copied the link to Ubuntu's download page, not the ISO file itself,
so Proxmox saved the HTML page.

**Fix:** Removed it and downloaded again using the direct link from
releases.ubuntu.com, then confirmed the size (3.8 GiB) and MIME type
(`application/x-iso9660-image`) before downloading.

**Learned:** Check a download's size and type, not just its name.

### Problem 2: VMs couldn't get an IP address on `vmbr0`
**What happened:** The Ubuntu installer on the Wazuh VM showed no DHCPv4 address,
while the Proxmox host itself worked normally.

**Cause:** My server connects to the router through a Wi-Fi extender. The extender
only passes traffic for one hardware (MAC) address, the server's own, so the router
never saw the VM's requests for an address.

**Fix:** I created a Proxmox SDN Simple zone (`natzone`) with a VNet (`vmnat`) on
`10.20.0.0/24`. Proxmox is the gateway at `10.20.0.1`, hands out addresses with DHCP
and uses SNAT to send VM traffic out with its own address, so the extender only ever
sees one device. I added a permanent route on my laptop so it can reach the VMs
through Proxmox:

`route -p add 10.20.0.0 mask 255.255.255.0 192.168.1.201`

**How I confirmed it:**
- `systemctl status dnsmasq@natzone` showed the full DHCP exchange (DISCOVER, OFFER,
  REQUEST, ACK).
- The installer screen still didn't show the address, so I set it statically to the
  same address Proxmox had reserved for the VM in IPAM.
- A ping from my laptop reached the VM with TTL 63, showing it passes through Proxmox.

**Trade-off:** Devices on my home network can't reach the VMs unless they have the
route added. That suits a security lab, because the VMs aren't exposed to the rest of
the house.

**Learned:** A network that works for the server doesn't always work for the VMs
behind it, so check what sits between the server and the router.

<p align="center">
  <img src="../images/p09-sdn-vnet.jpg" width="700" alt="SDN VNet"><br>
  <em>The vmnat VNet with its 10.20.0.0/24 subnet, gateway and SNAT.</em>
</p>
<br>

<p align="center">
  <img src="../images/p09-sdn-ipam.jpg" width="700" alt="SDN IPAM"><br>
  <em>Proxmox reserving 10.20.0.100 for the Wazuh VM.</em>
</p>
<br>

<p align="center">
  <img src="../images/p09-laptop-route.jpg" width="700" alt="Laptop route"><br>
  <em>The permanent route on my laptop, and a ping reaching the VM through Proxmox (TTL 63).</em>
</p>
<br>