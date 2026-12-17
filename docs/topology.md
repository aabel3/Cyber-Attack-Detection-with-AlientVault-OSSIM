# Topology

![Network diagram](../screenshots/01-network-topology.png)

| Host | Role | IP |
|---|---|---|
| Kali Linux | Attacker | `192.168.218.107` |
| Windows 10 | Victim (XAMPP + DVWA) | `192.168.218.102` |
| AlienVault OSSIM | SIEM / log collector | `192.168.218.101` |

All three machines are VMware Workstation VMs on the same virtual switch, so every attack and every detection happens on one isolated `192.168.218.0/24` network.

- **Windows 10** runs XAMPP (Apache + MySQL) with DVWA (Damn Vulnerable Web Application) installed as the target application, and its firewall is disabled for the exercise.
- **Kali Linux** is the attacker machine, used to run `hping3`, `nping`, and `Hydra`.
- **AlienVault OSSIM** is configured as a Host Intrusion Detection System (HIDS) agent on the Windows 10 host, and collects and correlates events from both machines.
