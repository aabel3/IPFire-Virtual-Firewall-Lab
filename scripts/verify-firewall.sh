#!/bin/bash
##################################################
#  IPFire Virtual Firewall Lab
#  verify-firewall.sh - check the GREEN client
#  Written by: Avraham Abel
##################################################
# Run on the Ubuntu client that sits on the GREEN network.
# Usage: ./verify-firewall.sh [ipfire-green-ip]    (default 192.168.1.1)

GREEN_IP="${1:-192.168.1.1}"
PASS=0; FAIL=0

check() {
  local name="$1"; shift
  if "$@" >/dev/null 2>&1; then echo "[ OK ]  $name"; PASS=$((PASS+1))
  else echo "[FAIL]  $name"; FAIL=$((FAIL+1)); fi
}

echo "=================================================="
echo " IPFire verification (GREEN client)"
echo "=================================================="

# 1. Client has an address on the GREEN subnet
check "Client has an address in ${GREEN_IP%.*}.0/24" bash -c "ip -4 addr | grep -q 'inet ${GREEN_IP%.*}\.'"
# 2. Default gateway is IPFire
check "Default gateway is $GREEN_IP" bash -c "ip route | grep -q '^default via $GREEN_IP'"
# 3. IPFire answers
check "IPFire GREEN interface answers ping" ping -c 2 -W 2 "$GREEN_IP"
# 4. WebGUI listens on 444
check "WebGUI answers on https://$GREEN_IP:444" curl -sk -o /dev/null --max-time 5 "https://$GREEN_IP:444/"
# 5. Traffic leaves through the RED side
check "Internet reachable by address (8.8.8.8)" ping -c 2 -W 3 8.8.8.8
# 6. DNS answered by IPFire (needs dig or nslookup)
dns_via_ipfire() {
  if command -v dig >/dev/null; then dig +short +time=3 +tries=1 @"$GREEN_IP" www.ipfire.org | grep -q .
  else nslookup www.ipfire.org "$GREEN_IP" | grep -q 'Address: [0-9]'; fi
}
check "DNS query answered by IPFire ($GREEN_IP)" dns_via_ipfire
# 7. NTP pool name resolves and answers ping
check "NTP pool name resolves (0.ca.pool.ntp.org)" getent hosts 0.ca.pool.ntp.org
check "NTP pool server answers ping"               ping -c 2 -W 3 0.ca.pool.ntp.org

echo "--------------------------------------------------"
echo "Result: $PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
