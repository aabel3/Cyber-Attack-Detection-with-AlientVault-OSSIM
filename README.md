# Cyber Attack Detection with AlienVault OSSIM

![Platform](https://img.shields.io/badge/Platform-VMware%20Workstation-607078) ![SIEM](https://img.shields.io/badge/SIEM-AlienVault%20OSSIM-00A3E0) ![Attacker](https://img.shields.io/badge/Attacker%20OS-Kali%20Linux-557C94)

A cybersecurity lab from a security incident response course: four attacks (DDoS/SYN flood, TCP scan, failed login attempts, and brute-force password cracking) run from a Kali Linux attacker against a Windows 10 victim, then detected and analyzed in AlienVault OSSIM and Wireshark.

**Last updated:** December 17, 2026

---

## 📚 Project Objectives

- Apply cybersecurity knowledge and tools to detect cyberattacks in a realistic incident-response exercise
- Set up and use a SIEM (AlienVault OSSIM) and Wireshark to detect, analyze, and explain mitigations for each attack in real time
- Practice explaining the purpose, methodology, and detection traces of common attack techniques

---

## 🗺️ Network Topology

![Network Topology](screenshots/01-network-topology.png)

| Host | Role | IP |
|---|---|---|
| Kali Linux | Attacker | `192.168.218.107` |
| Windows 10 | Victim (XAMPP + DVWA) | `192.168.218.102` |
| AlienVault OSSIM | SIEM | `192.168.218.101` |

See [docs/topology.md](docs/topology.md) for more detail.

---

## 📂 Repository Layout

```
Cyber-Attack-Detection-with-AlienVault-OSSIM/
├── README.md
├── .gitignore
├── docs/
│   ├── topology.md
│   ├── setup.md
│   ├── attack-01-ddos-synflood.md
│   ├── attack-02-tcp-scan.md
│   ├── attack-03-failed-logins.md
│   ├── attack-04-bruteforce.md
│   └── troubleshooting.md
├── screenshots/     21 figures referenced from the docs
└── scripts/         reference wrappers for each attack + a connectivity check
```

---

## 🧰 Requirements

- VMware Workstation (or similar) able to run 3 VMs on one isolated network
- Kali Linux (attacker) — `hping3`, `nping` (Nmap suite), `Hydra` all ship by default
- Windows 10 (victim) with XAMPP + DVWA installed
- AlienVault OSSIM, with the Windows 10 host added as an asset and its HIDS agent enabled
- Wireshark on the victim machine for packet-level verification

---

## ⚙️ Setup

Full steps are in [docs/setup.md](docs/setup.md). In short: stand up the three VMs on one network, disable the Windows firewall, install XAMPP + DVWA on the victim, add the victim to OSSIM with HIDS enabled, then confirm Kali can reach the victim.

---

## 🖥️ Configuration

| Attack | Tool | Target port |
|---|---|---|
| DDoS / SYN Flood | `hping3` | all (incrementing) |
| TCP Scan | `nping` | 21, 80, 663, 3389 |
| Failed Login Attempts | `Hydra` | 3389 (RDP) |
| Brute-Force Password Cracking | `Hydra` | 3389 (RDP) |

---

## ✅ Usage & Verification

```bash
# confirm the lab is set up correctly before attacking: Kali's tools are
# present, the three VMs can reach each other, DVWA is actually configured
# on the victim, and the OSSIM portal is up
./scripts/verify-lab-connectivity.sh <attacker-ip> <victim-ip> <siem-ip>

# run an attack (see each doc for the exact flags and what they mean)
./scripts/attack-ddos-synflood.sh <victim-ip>
./scripts/attack-tcp-scan.sh <victim-ip>
./scripts/attack-failed-logins.sh <victim-ip> <username> <wordlist>
./scripts/attack-bruteforce.sh <victim-ip> <username> <wordlist>
```

`verify-lab-connectivity.sh` checks the attacker's tools, reachability between all three VMs, that DVWA is actually installed and configured (not just that port 80 is open), and that the SIEM's web portal responds. It can't confirm the HIDS agent is actively forwarding events — check that in the OSSIM UI under **Environment > Detection > HIDS > Agents**. Each attack's expected detection evidence (OSSIM events, Wireshark captures) is documented alongside it in `docs/`.

---

## 🖼️ Screenshots

Identifying details (usernames, display names, host tags) are blacked out.

| # | Screenshot | File |
|---|---|---|
| 1 | Network topology | `screenshots/01-network-topology.png` |
| 2 | Port-scan concept | `screenshots/02-port-scan-concept.png` |
| 3 | Victim firewall disabled | `screenshots/03-firewall-disabled-victim.png` |
| 4 | XAMPP (Apache + MySQL) running | `screenshots/04-xampp-apache-mysql.png` |
| 5 | DVWA setup | `screenshots/05-dvwa-setup.png` |
| 6 | Victim added to OSSIM, HIDS active | `screenshots/06-ossim-host-added-hids.png` |
| 7 | hping3 SYN flood | `screenshots/07-hping-ddos-syn-flood.png` |
| 8 | OSSIM capturing the flood | `screenshots/08-ossim-ddos-connections.png` |
| 9 | Wireshark SYN flood capture | `screenshots/09-wireshark-ddos-syn.png` |
| 10 | nping TCP scan | `screenshots/10-nping-tcp-scan.png` |
| 11 | Wireshark TCP scan capture | `screenshots/11-wireshark-tcp-scan.png` |
| 12 | OSSIM detecting the scan | `screenshots/12-ossim-tcp-scan-detection.png` |
| 13 | Hydra starting failed-login attempt | `screenshots/13-hydra-failed-login-start.png` |
| 14 | OSSIM capturing failed logins | `screenshots/14-ossim-failed-login-capture.png` |
| 15 | Wireshark RDP handshake traffic | `screenshots/15-wireshark-rdp-handshake.png` |
| 16 | Hydra starting brute-force attempt | `screenshots/16-hydra-bruteforce-start.png` |
| 17 | Successful brute-force login | `screenshots/17-hydra-bruteforce-success.png` |
| 18 | AlienVault attack traces | `screenshots/18-alienvault-attack-traces.png` |
| 19 | AlienVault attack type / IPs | `screenshots/19-alienvault-attack-type.png` |
| 20 | Wireshark cross-reference on RDP/3389 | `screenshots/20-wireshark-rdp-port-3389.png` |
| 21 | AlienVault failed-login logs | `screenshots/21-alienvault-failed-logins.png` |

---

## 🔍 How It Works

Each attack leaves artifacts that a SIEM and a packet sniffer both pick up, just in different forms: OSSIM correlates events (connection floods, port-scan patterns, login failures, attack classifications) into readable alerts, while Wireshark shows the same activity at the raw packet level. Comparing the two gives a fuller picture than either alone — and shows where a SIEM's default correlation rules (like a brute-force threshold) can miss a patient attacker.

---

## 💰 Cost & Cleanup

This is a fully local VM lab — no cloud resources to clean up. Snapshot each VM before running attacks so the environment can be reset between test runs.

---

## 🔐 Security Notes

- Run every attack script only against a lab target you own or are explicitly authorized to test.
- The victim's firewall is deliberately disabled for this exercise only — never leave a real system this way.
- Wordlists are not included in this repository (see `.gitignore`); supply your own.
- `screenshots/17-hydra-bruteforce-success.png` has the cracked password blacked out even though it was only ever a lab-only test password.

---

## 📖 References

- [hping3 — Kali Tools](https://www.kali.org/tools/hping3/)
- [Hydra — Kali Tools](https://www.kali.org/tools/hydra/)
- [Nmap: TCP Connect Scan](https://nmap.org/book/scan-methods-connect-scan.html)
- [Cloudflare: What Is a Computer Port?](https://www.cloudflare.com/learning/network-layer/what-is-a-computer-port/)
