#!/usr/bin/env bash
set -euo pipefail

ROLE="${1:-}"
RP_IP="10.16.20.10"

if [[ "$ROLE" != "be01" && "$ROLE" != "be02" ]]; then
  echo "Cach dung: sudo bash $0 {be01|be02}"
  exit 1
fi

ufw --force reset
ufw default deny incoming
ufw default allow outgoing
ufw allow ssh

if [[ "$ROLE" == "be01" ]]; then
  ufw allow from "$RP_IP" to any port 8080 proto tcp
  ufw allow from "$RP_IP" to any port 8081 proto tcp
else
  ufw allow from "$RP_IP" to any port 8080 proto tcp
  ufw allow from "$RP_IP" to any port 8082 proto tcp
fi

ufw --force enable
ufw status verbose