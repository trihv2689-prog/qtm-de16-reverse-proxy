#!/usr/bin/env bash
set -euo pipefail

SSL_DIR="/etc/nginx/ssl"
CA_DIR="/etc/nginx/ssl/ca"
DOMAIN="portal.corp.lab"

mkdir -p "$SSL_DIR" "$CA_DIR"
chmod 700 "$CA_DIR"

echo "[1/4] Tao Internal CA (rootCA.key, rootCA.crt)..."
openssl genrsa -out "${CA_DIR}/rootCA.key" 4096
openssl req -x509 -new -nodes \
  -key "${CA_DIR}/rootCA.key" \
  -sha256 -days 1825 \
  -subj "/C=VN/ST=HCMC/L=HCMC/O=QTM-De16/CN=Corp-Lab-Root-CA" \
  -out "${CA_DIR}/rootCA.crt"

echo "[2/4] Tao private key va CSR cho server (${DOMAIN})..."
openssl genrsa -out "${SSL_DIR}/corp-lab.key" 2048
chmod 600 "${SSL_DIR}/corp-lab.key"

openssl req -new \
  -key "${SSL_DIR}/corp-lab.key" \
  -subj "/C=VN/ST=HCMC/L=HCMC/O=QTM-De16/CN=${DOMAIN}" \
  -out "${SSL_DIR}/corp-lab.csr"

cat > "${SSL_DIR}/corp-lab.ext" <<EOF
authorityKeyIdentifier=keyid,issuer
basicConstraints=CA:FALSE
keyUsage = digitalSignature, nonRepudiation, keyEncipherment, dataEncipherment
subjectAltName = @alt_names

[alt_names]
DNS.1 = portal.corp.lab
DNS.2 = api.corp.lab
DNS.3 = *.corp.lab
EOF

echo "[3/4] Ky chung thu server bang Internal CA..."
openssl x509 -req \
  -in "${SSL_DIR}/corp-lab.csr" \
  -CA "${CA_DIR}/rootCA.crt" \
  -CAkey "${CA_DIR}/rootCA.key" \
  -CAcreateserial \
  -out "${SSL_DIR}/corp-lab.crt" \
  -days 825 -sha256 \
  -extfile "${SSL_DIR}/corp-lab.ext"

echo "[4/4] Tao file fullchain dung cho Nginx..."
cat "${SSL_DIR}/corp-lab.crt" "${CA_DIR}/rootCA.crt" > "${SSL_DIR}/corp-lab-fullchain.crt"

rm -f "${SSL_DIR}/corp-lab.csr" "${SSL_DIR}/corp-lab.ext"
echo "Hoan tat! Luu y: KHONG commit file .key len Git."
echo " - Fullchain: ${SSL_DIR}/corp-lab-fullchain.crt"
echo " - Key:       ${SSL_DIR}/corp-lab.key"
echo " - CA public: ${CA_DIR}/rootCA.crt (copy sang client01 de trust)"