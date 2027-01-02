cat << 'EOF' > README.md

# Đề tài 16 – Reverse Proxy Linux đa dịch vụ với TLS và nhật ký tập trung

Dự án triển khai mô hình Reverse Proxy dùng Nginx trên Linux, hỗ trợ TLS tự ký nội bộ, cân bằng tải, truy vết `X-Request-ID` và gom log tập trung bằng `rsyslog` về máy `log01`.

## 1. Sơ đồ mạng & IP (VMware – 2 LAN Segment)

- `NET-EDGE` (`10.16.10.0/24`): mạng biên phía client
- `NET-BACKEND` (`10.16.20.0/24`): mạng nội bộ backend và log server

| Máy ảo     | Vai trò                               | Mạng                       | IP tĩnh                             |
| :--------- | :------------------------------------ | :------------------------- | :---------------------------------- |
| `client01` | Máy khách kiểm thử                    | `NET-EDGE`                 | `10.16.10.50/24`                    |
| `rp01`     | Nginx Reverse Proxy + TLS             | `NET-EDGE` / `NET-BACKEND` | `10.16.10.10/24` / `10.16.20.10/24` |
| `be01`     | Backend node 1 (`app.py`: 8080, 8081) | `NET-BACKEND`              | `10.16.20.11/24`                    |
| `be02`     | Backend node 2 (`app.py`: 8080, 8082) | `NET-BACKEND`              | `10.16.20.12/24`                    |
| `log01`    | Rsyslog central server (TCP 514)      | `NET-BACKEND`              | `10.16.20.20/24`                    |

## 2. Cấu trúc thư mục

- `configs/backends/`: `app.py` (Python HTTP server trả JSON log, hỗ trợ `/health` và `X-Request-ID`), `run-backend.sh`.
- `configs/logging/`: `rsyslog-client.conf`, `rsyslog-server.conf`, `logrotate-central`, `proxy-nginx-log.conf`, `proxy-request-id.conf`.
- `configs/nginx/`: cấu hình Nginx Reverse Proxy, upstream, TLS và trang lỗi `custom_50x.html`.
- `scripts/`: `generate-certs.sh`, `backup-rollback.sh`, `setup-ufw-backend.sh`.
- `tests/`: `test_matrix.md` (bảng kịch bản kiểm thử và lệnh `curl`).
- `evidence/`: ảnh chụp minh chứng `E01`–`E11`.

## 3. Các bước triển khai nhanh

1. **Dựng hạ tầng:** Tạo 2 LAN Segment (`NET-EDGE`, `NET-BACKEND`), đặt IP tĩnh bằng Netplan cho 5 máy. Khai báo `/etc/hosts` trên `client01`:
   ```text
   10.16.10.10 portal.corp.lab api.corp.lab
   ```
