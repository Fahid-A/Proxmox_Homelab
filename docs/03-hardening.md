# 3. Host hardening

## What I did
I secured both ways into the Proxmox server before building any labs on it.

| Way in | Port | Protection |
| --- | --- | --- |
| Web interface | 8006 | Root password plus TOTP two-factor authentication, with recovery keys stored in a password manager |
| SSH | 22 | Ed25519 key-based login only, with password authentication disabled |
| From the internet | – | Nothing exposed, with no port forwarding on my router |

To set up key-based login, I added my laptop's public key to the server's
`authorized_keys` file, confirmed I could log in with it, and only then turned off
password authentication in `/etc/ssh/sshd_config`.

## Why
This server controls every VM in my labs, including deliberately vulnerable ones, so
it needs to be the most trustworthy machine in the setup.

Password logins over SSH can be brute-forced across the network, which is exactly
the attack I simulate later in my SIEM lab. With key-based login the server never
asks for a password at all. My laptop proves its identity by signing a random
challenge with its private key, which never leaves the laptop and is itself
protected by a passphrase. An attacker would need both the key file and the
passphrase, which is effectively two factors.

| | Before | After |
| --- | --- | --- |
| What gets you in over SSH | Root password or key | Key only |
| Can it be guessed over the network? | Yes | No |
| What an attacker needs | The password | My private key file and its passphrase |

The web interface gets the same idea through TOTP. A stolen password alone isn't
enough without the six-digit code from my phone. Leaving port forwarding off means
neither login page is reachable from the internet in the first place.

## Result
<p align="center">
  <img src="../images/p04-two-factor-list.jpg" width="700" alt="Two-factor settings"><br>
  <em>TOTP and recovery keys configured for the root account.</em>
</p>
<br>

<p align="center">
  <img src="../images/p04-sshd-password-no.jpg" width="700" alt="SSH password authentication disabled"><br>
  <em>The SSH server's live configuration confirms password authentication is off.</em>
</p>
<br>

<p align="center">
  <img src="../images/p04-permission-denied.jpg" width="700" alt="Login without a key refused"><br>
  <em>Connecting without a key is refused immediately, with no password prompt offered.</em>
</p>
<br>

<p align="center">
  <img src="../images/p04-no-port-mapping.jpg" width="700" alt="No port forwarding"><br>
  <em>No ports forwarded on the home router, so nothing is reachable from the internet.</em>
</p>
<br>

## Problems and fixes

### Problem 1: Forgotten SSH key passphrase
**What happened:** When I first tried key-based login, I couldn't remember the
passphrase I'd set when creating the key.
**Cause:** The passphrase encrypts the private key and isn't stored anywhere, so it
can't be recovered or reset.
**Fix:** Generated a new key pair, saved the new passphrase in my password manager,
replaced the public key on GitHub, and added it to the server.
**Learned:** Save secrets in a password manager the moment you create them, and
know which ones can't be recovered.

### Problem 2: GitHub rejecting my key afterwards
**What happened:** Cloning a repo failed with `Permission denied (publickey)`.
**Cause:** GitHub still held my old public key. SSH didn't even ask for my
passphrase, because the server rejected the key before it needed unlocking.
**Fix:** Replaced the old key on GitHub with the new one and tested with
`ssh -T git@github.com`.
**Learned:** When a key changes, every service that trusts it needs updating.