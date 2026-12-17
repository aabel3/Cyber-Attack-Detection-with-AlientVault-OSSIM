#!/bin/bash
##################################################
# attack-tcp-scan.sh
# Reference wrapper for Attack 2 (TCP scan) from docs/attack-02-tcp-scan.md
# Usage: ./attack-tcp-scan.sh <target-ip> [ports]
# Run only against a lab target you own or are authorized to test.
##################################################

if [ $# -lt 1 ]; then
    echo "Usage: $0 <target-ip> [ports]"
    exit 1
fi

TARGET="$1"
PORTS="${2:-21,80,663,3389}"

nping --tcp-connect -p "$PORTS" "$TARGET"
