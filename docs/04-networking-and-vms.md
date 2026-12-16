# 4. Lab networks and VM standards

## What I did
I created three isolated virtual networks for my labs, downloaded the installers onto
the server, and set standard settings and a snapshot routine for every VM.

| Bridge | Connected to | Used for |
| --- | --- | --- |
| `vmbr0` | Wired NIC, so the home network and internet | Installing software in VMs, reaching dashboards |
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

Every VM is built on `vmbr0` so it can download software, then moved to its lab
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
None so far.
