#!/usr/bin/env bash
set -euo pipefail

BACKUP_ROOT="/var/backups/nginx-de16"
ACTION="${1:-}"
TARGET_DIR="${2:-}"

mkdir -p "$BACKUP_ROOT"

case "$ACTION" in
  backup)
    TS="$(date +%Y%m%d_%H%M%S)"
    DEST="${BACKUP_ROOT}/${TS}"
    mkdir -p "$DEST"
    cp -a /etc/nginx/conf.d "$DEST/"
    cp -a /etc/nginx/sites-available "$DEST/"
    echo "[OK] Da backup cau hinh Nginx vao: $DEST"
    ;;

  apply)
    echo "[INFO] Kiem tra cu phap bang nginx -t..."
    if nginx -t; then
      systemctl reload nginx
      echo "[OK] Cu phap hop le. Da reload Nginx."
    else
      echo "[ERR] nginx -t that bai! Khong reload. Chay rollback neu can."
      exit 1
    fi
    ;;

  rollback)
    if [[ -z "$TARGET_DIR" ]]; then
      TARGET_DIR="$(ls -1d "${BACKUP_ROOT}"/* 2>/dev/null | sort | tail -n 1 || true)"
    fi
    if [[ -z "$TARGET_DIR" || ! -d "$TARGET_DIR" ]]; then
      echo "[ERR] Khong tim thay ban backup de rollback."
      exit 1
    fi
    echo "[INFO] Khoi phuc cau hinh tu: $TARGET_DIR"
    rm -rf /etc/nginx/conf.d /etc/nginx/sites-available
    cp -a "${TARGET_DIR}/conf.d" /etc/nginx/
    cp -a "${TARGET_DIR}/sites-available" /etc/nginx/
    nginx -t && systemctl reload nginx
    echo "[OK] Rollback va reload Nginx thanh cong."
    ;;

  *)
    echo "Cach dung:"
    echo "  sudo bash $0 backup"
    echo "  sudo bash $0 apply"
    echo "  sudo bash $0 rollback [duong-dan-backup]"
    exit 1
    ;;
esac