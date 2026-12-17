# Attack 2: TCP Scan

## Explanation

A TCP scan probes a target's TCP ports to find out which are open, closed, or filtered, taking advantage of the three-way handshake: the scanner sends a SYN, and the response (SYN-ACK for open, RST for closed, or nothing for filtered) reveals the port's state. Security professionals and ethical hackers use this to assess exposure; attackers use it the same way to find a way in.

## Task

```bash
nping --tcp-connect -p 21,80,663,3389 192.168.218.102
```

![nping TCP scan](../screenshots/10-nping-tcp-scan.png)

Ports chosen for this exercise:

| Port | Service | Notes |
|---|---|---|
| 21 | FTP | File transfer between client and server |
| 80 | HTTP | Standard web traffic |
| 663 | Reserved / PCoIP | Sometimes used for remote-desktop-style protocols |
| 3389 | RDP | Remote Desktop Protocol — convenient for admins, but a common target |

## Detection and mitigation

Wireshark on the victim shows the TCP handshakes being attempted against each scanned port. In OSSIM, the scan appears as a rising count of TCP flows over time as more ports are probed — the more ports scanned, the more clearly the traffic pattern shows up as a spike in the graph.

![Wireshark TCP scan capture](../screenshots/11-wireshark-tcp-scan.png)
![OSSIM detecting the scan](../screenshots/12-ossim-tcp-scan-detection.png)

**Mitigation:** close or firewall unused ports, rate-limit connection attempts per source IP, and alert on scans that touch an unusually wide spread of ports in a short time.
