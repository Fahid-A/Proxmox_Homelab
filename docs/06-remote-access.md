# 6. Remote access

## What I did
I set up Tailscale so I can reach the Proxmox server from outside my home network
without opening any ports on my router. The server, my laptop and my phone are
joined to a private, encrypted network that only devices signed into my account
can access.

| Device | Role |
| --- | --- |
| Proxmox host | Reachable at its Tailscale address on ports 8006 (web) and 22 (SSH) |
| Laptop | Remote SSH and web access |
| Phone | Remote web access for quick checks |

The Tailscale account uses my GitHub login, which already has two-factor
authentication. I disabled key expiry on the server only, so it can't drop off the
network while I'm away, while my laptop and phone still re-authenticate regularly.

## Why
Port forwarding would expose the Proxmox login page and SSH to the whole internet,
where they would be scanned constantly. Tailscale gives the same remote access while
keeping the server invisible to everyone else. Each device makes an outgoing
connection to my private network, so nothing on my router changes.

I deliberately didn't enable Tailscale's subnet router or exit node features. Only
the Proxmox host itself is reachable remotely, and the isolated lab networks stay
isolated.

## Result
<p align="center">
  <img src="../images/p07-phone-remote.jpg" width="350" alt="Remote access from phone"><br>
  <em>Proxmox dashboard opened on my phone over 4G (no Wi-Fi), through Tailscale. The key icon shows the VPN is active.</em>
</p>
<br>

<p align="center">
  <img src="../images/p07-tailscale-devices.jpg" width="700" alt="Tailscale devices"><br>
  <em>The three devices on my private network, with key expiry disabled on the server. Addresses and account details blurred.</em>
</p>
<br>

<p align="center">
  <img src="../images/p07-tailscale-status.jpg" width="700" alt="Tailscale status"><br>
  <em>The Proxmox host connected to the network.</em>
</p>
<br>

## Problems and fixes
None so far.