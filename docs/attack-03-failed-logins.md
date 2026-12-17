# Attack 3: Failed Login Attempts

## Explanation

An attacker who already knows (or guesses) a valid username can use a wordlist to try passwords one at a time, either locally or over a remote protocol such as RDP or SSH. Kali includes several tools for this (Hydra, Medusa, Ncrack); this exercise uses **Hydra** against the victim's RDP service (port 3389). A failed login attempt is not suspicious on its own, but a burst of them from one source, or attempts outside normal hours, is a useful signal.

## Task

```bash
hydra -s 3389 -V -l <username> -P <wordlist> -e s -t 4 -w 15 192.168.218.102 rdp
```

- `-s 3389` targets the RDP port
- `-V` shows every attempted username/password pair
- `-l <username>` supplies a single known username
- `-P <wordlist>` supplies the password list
- `-e s` also tries a blank password
- `-t 4` runs 4 attempts in parallel
- `-w 15` waits 15 seconds between retries (to slide under a typical account-lockout policy)

![Hydra starting the attack](../screenshots/13-hydra-failed-login-start.png)

## Detection and mitigation

OSSIM logs each attempt as a "Login Failure – unknown user or bad password," recording the attacker's IP as the source and the victim's IP as the destination. Because Hydra's `-w 15` delay spaces attempts out, OSSIM's built-in brute-force threshold wasn't triggered in this run — a reminder that timing, not just volume, matters for detection. Wireshark separately shows the back-and-forth RDP/TLS handshake traffic (Negotiate Request, Client Hello, Server Hello, Certificate, Server Key Exchange) between the two hosts.

![OSSIM capturing failed logins](../screenshots/14-ossim-failed-login-capture.png)
![Wireshark RDP handshake traffic](../screenshots/15-wireshark-rdp-handshake.png)

**Mitigation:** account lockout after a small number of failures, tighter detection thresholds that account for slow/low-and-slow attempts, and MFA on remote-access protocols.
