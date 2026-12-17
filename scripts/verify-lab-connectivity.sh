#!/bin/bash
##################################################
# verify-lab-connectivity.sh
# Checks that the three lab VMs are reachable AND correctly configured
# before running an attack script. Run this from the Kali attacker VM.
# Usage: ./verify-lab-connectivity.sh <attacker-ip> <victim-ip> <siem-ip>
##################################################

if [ $# -ne 3 ]; then
    echo "Usage: $0 <attacker-ip> <victim-ip> <siem-ip>"
    exit 1
fi

ATTACKER="$1"
VICTIM="$2"
SIEM="$3"
PASS=0
FAIL=0

check() {
    local desc="$1"; shift
    if "$@" >/dev/null 2>&1; then
        echo "[ OK ] $desc"; PASS=$((PASS+1))
    else
        echo "[FAIL] $desc"; FAIL=$((FAIL+1))
    fi
}

echo "##################################################"
echo "# Lab connectivity and configuration check"
echo "##################################################"

echo; echo "1. Attacker (Kali) tools"
check "hping3 installed" which hping3
check "nping installed" which nping
check "hydra installed" which hydra

echo; echo "2. Reachability"
check "Attacker (${ATTACKER}) reachable" ping -c 1 -W 2 "$ATTACKER"
check "Victim (${VICTIM}) reachable" ping -c 1 -W 2 "$VICTIM"
check "SIEM (${SIEM}) reachable" ping -c 1 -W 2 "$SIEM"

echo; echo "3. Victim (XAMPP + DVWA)"
check "Victim HTTP (80) open" bash -c "echo > /dev/tcp/${VICTIM}/80"
check "Victim RDP (3389) open" bash -c "echo > /dev/tcp/${VICTIM}/3389"
check "DVWA login page responds" bash -c "curl -sf --max-time 5 http://${VICTIM}/dvwa/login.php | grep -qi 'Damn Vulnerable Web'"
check "DVWA setup page no longer flags missing config" bash -c "! curl -sf --max-time 5 http://${VICTIM}/dvwa/setup.php | grep -qi 'config.inc.php.*not found'"

echo; echo "4. SIEM (AlienVault OSSIM)"
check "SIEM web portal (443) open" bash -c "echo > /dev/tcp/${SIEM}/443"
check "SIEM web portal responds" bash -c "curl -skf --max-time 5 https://${SIEM}/ -o /dev/null"

echo
echo "Result: ${PASS} passed, ${FAIL} failed"
echo
echo "Note: this script confirms the victim's web app and the SIEM's portal are"
echo "reachable and responding. It cannot confirm the HIDS agent is actively"
echo "forwarding events -- check that in the OSSIM web UI under"
echo "Environment > Detection > HIDS > Agents."
[ "$FAIL" -eq 0 ]
