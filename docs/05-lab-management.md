# 5. Lab management

## What I did
I planned VM IDs for both labs, created a resource pool for each, and wrote a
script that starts, stops or checks a whole lab with one command.

| VM ID | Name | Lab |
| --- | --- | --- |
| 101 | wazuh | SIEM |
| 102 | ubuntu-victim | SIEM |
| 103 | win-victim | SIEM |
| 104 | kali-siem | SIEM |
| 201 | firewall | OT |
| 202 | openplc | OT |
| 203 | hmi | OT |
| 204 | kali-ot | OT |

The [lab script](../scripts/lab) starts VMs in a set order 20 seconds apart, so the
Wazuh server is ready before the victims send it logs, and the firewall is up before
the OT machines that route through it. It shuts down in reverse order, asking each
VM to shut down cleanly and only forcing it off after two minutes.

```bash
lab status siem    # show what's running
lab start siem     # start the SIEM lab
lab stop siem      # shut it down cleanly
lab start ot       # then switch to the OT lab
```

## Why
The server has 15.3 GB of usable RAM, which isn't enough to run both labs at once.

| | RAM |
| --- | --- |
| Proxmox itself | ~2 GB |
| SIEM lab | 13 GB |
| OT lab | 7 GB |
| Both together | ~22 GB |

Overcommitting RAM would cause Linux to start killing VMs at random. Treating each
lab as a single unit that's switched on and off keeps the server stable. The ID
scheme and pools also make it obvious which lab any VM belongs to.

## Result
<p align="center">
  <img src="../images/p06-lab-status.jpg" width="700" alt="lab script output"><br>
  <em>The lab script's usage message, and a status check before any VMs exist.</em>
</p>
<br>

<p align="center">
  <img src="../images/p06-pools.jpg" width="700" alt="Resource pools"><br>
  <em>A resource pool for each lab. VMs are added as each one is built.</em>
</p>
<br>

## Problems and fixes
None so far.