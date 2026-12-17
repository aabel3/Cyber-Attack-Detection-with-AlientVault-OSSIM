# Troubleshooting

## OSSIM doesn't flag a slow brute-force / password-spray attempt

OSSIM's default brute-force correlation rule looks for a burst of failures in a short window. Hydra's `-w <seconds>` delay (used in Attack 3) can keep the attempt under that threshold even though every attempt still shows up as an individual "Login Failure" event. Tune the correlation rule's time window and failure count to match what you expect from a patient attacker, rather than relying on the default.

## HIDS agent on the victim shows no events

Confirm the OSSIM HIDS agent was actually installed and started on the Windows 10 host (not just added as an asset), and that the host can reach OSSIM on its management IP. An asset with HIDS added but inactive won't forward Windows event logs.

## Hydra reports "connection failed to establish" after a correct-looking password

This happened in this lab when the RDP session itself couldn't complete (client/server negotiation issues over the VM network), even though Hydra had already found a valid credential. Treat Hydra's "password found" result and an actual interactive login as two separate things to verify.

## Wireshark shows no traffic for an attack

Double-check the capture interface matches the one carrying traffic to/from the victim's lab IP — in a VM, make sure you're sniffing the virtual NIC on the isolated lab segment and not a bridged/NAT interface instead.
