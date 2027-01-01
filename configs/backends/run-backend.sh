#!/usr/bin/env bash
set -euo pipefail

ROLE="${1:-}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_FILE="${SCRIPT_DIR}/app.py"

if [[ "$ROLE" == "be01" ]]; then
  echo "Khoi dong backend cho be01 (8080 Portal, 8081 App1)..."
  NODE_NAME=be01 APP_NAME="Portal" PORT=8080 nohup python3 "$APP_FILE" > /var/log/be01_8080.log 2>&1 &
  NODE_NAME=be01 APP_NAME="App1"   PORT=8081 nohup python3 "$APP_FILE" > /var/log/be01_8081.log 2>&1 &
elif [[ "$ROLE" == "be02" ]]; then
  echo "Khoi dong backend cho be02 (8080 Portal, 8082 App2)..."
  NODE_NAME=be02 APP_NAME="Portal" PORT=8080 nohup python3 "$APP_FILE" > /var/log/be02_8080.log 2>&1 &
  NODE_NAME=be02 APP_NAME="App2"   PORT=8082 nohup python3 "$APP_FILE" > /var/log/be02_8082.log 2>&1 &
else
  echo "Cach dung: sudo bash $0 {be01|be02}"
  exit 1
fi

echo "Hoan tat! Kiem tra: curl http://127.0.0.1:8080/health"