# Lab Setup

A full walkthrough for building this lab from scratch: three VMs on one isolated network, a vulnerable web app on the victim, and a SIEM watching it.

## 1. Create the three VMs

In VMware Workstation (VirtualBox works the same way), create three VMs **on the same virtual network** so they can all reach each other, and ideally NAT'd or host-only so the attack traffic stays inside the lab:

| VM | Guest OS | Suggested specs | Role |
|---|---|---|---|
| `victim` | Windows 10 | 2 CPU, 4 GB RAM, 40 GB disk | Runs XAMPP + DVWA |
| `attacker` | Kali Linux | 2 CPU, 2 GB RAM, 20 GB disk | Runs the attack tools |
| `siem` | AlienVault OSSIM | 2–4 CPU, 4–8 GB RAM, 50 GB disk, 2 NICs (E1000) | Collects and correlates events |

AlienVault OSSIM does not support paravirtualization and needs full virtualization for networking and storage; its minimum specs are 2 CPU cores, 4–8 GB RAM, a 50 GB disk, and E1000-compatible network cards. Give the SIEM VM two network adapters if your setup separates a management interface from a monitoring interface — one is enough for a small lab like this one.

## 2. Install AlienVault OSSIM

1. Download the AlienVault OSSIM ISO from the AlienVault/LevelBlue OSSIM product page.
2. Create the `siem` VM using the ISO as its boot/installation source.
3. Boot from the ISO and choose the install option at the boot menu.
4. Work through the installer's setup options, then set a root password (used for the console login) and your time zone when prompted.
5. Let the installer finish and reboot.
6. Log in at the console for the first time with the `root` account and the password you set during installation.
7. Run `alienvault-setup` from the console to configure the management network interface (a static IP on your lab network), then apply the change — `alienvault-reconfig` writes it.
8. Once networking is up, open a browser to `https://<siem-ip>/` and complete the first-run web setup wizard (admin account, organization name).

## 3. Set up the victim (Windows 10 + XAMPP + DVWA)

1. **Disable Windows Defender Firewall** on the victim so the exercise traffic isn't blocked at the host (`screenshots/03-firewall-disabled-victim.png`).
2. **Install XAMPP**: the simplest way to get DVWA running on Windows, since it bundles Apache, MariaDB, PHP and phpMyAdmin in one installer. Download it from apachefriends.org and run the installer.
3. **Start Apache and MySQL** from the XAMPP Control Panel (`screenshots/04-xampp-apache-mysql.png`).
4. **Install DVWA**: download DVWA (ethicalhack3r/DVWA on GitHub) and place the unzipped files in a new `dvwa` folder inside XAMPP's `htdocs` directory.
5. **Create the config file**: DVWA ships a template config file that has to be copied into place — on Windows, copy `config\config.inc.php.dist` to `config\config.inc.php` (watch for hidden file extensions, or you can end up with `config.inc.php.dist.php` by mistake).
6. **Create the database**: open phpMyAdmin and create a new database named `dvwa`. Match the database name/user/password in `config.inc.php` to what you created (DVWA's defaults are `db_user = root`, `db_password` blank or `p@ssw0rd`, `db_database = dvwa` — change these for anything beyond a disposable lab).
7. **Run the DVWA setup page**: browse to `http://localhost/dvwa/setup.php` and click **Create / Reset Database** (`screenshots/05-dvwa-setup.png`). This creates (or resets) the database with some starter data.
8. Log in to DVWA. The default credentials are username `admin`, password `password` — change these immediately, since brute-forcing a weak login like that is exactly what Attack 4 in this lab demonstrates.

## 4. Add the victim to OSSIM and enable HIDS

1. In the OSSIM web UI, go to **Environment > Assets & Groups > Assets** and add the Windows 10 victim as a new asset (hostname/IP, OS).
2. Go to **Environment > Detection > HIDS > Agents**, add a new agent for that host, and let OSSIM generate its key.
3. On the New HIDS Agent screen, select the host from the asset tree (OSSIM auto-fills the agent name and IP), save, then deploy the agent — OSSIM can push the Windows installer automatically, or you can download and run it on the host yourself.
4. Confirm the agent shows as active and events are arriving (`screenshots/06-ossim-host-added-hids.png`).

## 5. Confirm the attacker machine

Kali Linux ships with every tool this lab needs pre-installed. From a terminal on the attacker VM, confirm each is present:

```bash
hping3 --version
nping --version
hydra -h
```

- `hping3` — packet generator used for the DDoS/SYN flood
- `nping` (part of the Nmap suite) — used for the TCP scan
- `Hydra` — used for the failed-login and brute-force password attacks

## 6. Confirm reachability before attacking

From the attacker VM, confirm the victim's open ports with a scan (conceptually shown in `screenshots/02-port-scan-concept.png`), and open Wireshark on the victim machine, capturing on the interface connected to the lab network, before running any attack script.

Once all three VMs are up and talking to each other, move on to the per-attack docs (`attack-01-ddos-synflood.md` through `attack-04-bruteforce.md`) and `scripts/verify-lab-connectivity.sh`.
