# Attack 1: DDoS / SYN Flood

## Explanation

A DDoS SYN flood is a denial-of-service attack that overwhelms a server with a flood of SYN (synchronize) packets as part of the TCP three-way handshake, but never completes the handshake with a final ACK. This leaves connections half-open and consumes the target's connection table, exhausting it so it can no longer serve legitimate traffic. `hping3` is an open-source packet generator and analyzer commonly used to simulate this kind of flood.

## Task

Run from the Kali attacker machine:

```bash
hping3 -S --flood --rand-source 192.168.218.102 -p ++1
```

- `-S` sends SYN packets, simulating the start of a TCP handshake
- `--flood` sends packets as fast as possible
- `--rand-source` spoofs the source IP of each packet to make filtering harder
- `192.168.218.102` is the target (victim) IP
- `-p ++1` starts at port 1 and increments the destination port for every packet

![hping3 SYN flood](../screenshots/07-hping-ddos-syn-flood.png)

## Detection and mitigation

OSSIM and Wireshark both show the flood as a burst of TCP connection requests from random, spoofed source IPs and ports hitting many different destination ports on the victim (including unrelated ports such as PostgreSQL 5432, MySQL 4333 and Oracle SQL 1521). Depending on whether the targeted port is listening, the victim responds with either a SYN-ACK (open port) or a RST, ACK (closed port).

![OSSIM capturing the flood](../screenshots/08-ossim-ddos-connections.png)
![Wireshark SYN flood capture](../screenshots/09-wireshark-ddos-syn.png)

**Mitigation:** SYN cookies, connection-rate limiting on the firewall/load balancer, and dropping traffic with obviously spoofed or non-routable source addresses.
