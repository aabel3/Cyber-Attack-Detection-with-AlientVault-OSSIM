# Attack 4: Password Cracking (Brute Force)

## Explanation

Brute-force password cracking tries every candidate in a wordlist against a known username until one succeeds. **Hydra** is used here again (a credential-hash tool was tried first but pulling usable hashes from the Windows 10 victim proved impractical, so Hydra's online guessing was used instead), targeting RDP (port 3389) — a protocol commonly exposed for remote work and therefore a realistic target.

## Task

```bash
hydra -s 3389 -V -l <username> -P <wordlist> -t 4 192.168.218.102 rdp
```

Same option meanings as Attack 3, without the delay or blank-password flags — here the run is allowed to move faster since the goal is simply to demonstrate a successful crack.

![Hydra running the brute-force attempt](../screenshots/16-hydra-bruteforce-start.png)
![Successful brute-force login](../screenshots/17-hydra-bruteforce-success.png)

## Detection and mitigation

AlienVault OSSIM logged the attack's traces, identifying the attacker's IP as the source host for the resulting security events, and categorized it as a brute-force Windows authentication attack with the correct target and source IPs. Cross-referencing in Wireshark confirmed port 3389 (RDP) as the exploited protocol, and OSSIM's event log showed the string of failed logins that preceded the eventual success.

![AlienVault traces of the attack](../screenshots/18-alienvault-attack-traces.png)
![AlienVault attack type and IPs](../screenshots/19-alienvault-attack-type.png)
![Wireshark cross-reference on RDP/3389](../screenshots/20-wireshark-rdp-port-3389.png)
![AlienVault failed-login logs](../screenshots/21-alienvault-failed-logins.png)

**Mitigation:**

1. Use strong passwords with varied character types and length
2. Never reuse passwords across services
3. Enable multi-factor authentication (MFA) or passkeys
4. Back these up with organizational policy and user training
