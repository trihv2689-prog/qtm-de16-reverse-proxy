#### Tạo `tests/test_matrix.md`

Dán nguyên cụm lệnh sau vào Git Bash:

```bash
mkdir -p tests
cat << 'EOF' > tests/test_matrix.md
# Bảng kiểm thử (Test Matrix) – Đề tài 16

Thực hiện từ máy **`client01` (`10.16.10.50`)**, trừ các mục ghi rõ thực hiện trên máy khác.

| Mã | Mục tiêu kiểm thử | Lệnh thực hiện | Kết quả mong đợi | Ảnh minh chứng |
| :--- | :--- | :--- | :--- | :--- |
| TC01 | Cô lập mạng: `client01` ping `rp01` được, không ping thẳng `be01` | `ping -c 2 10.16.10.10 && ping -c 2 10.16.20.11` | `10.16.10.10` thông; `10.16.20.11` unreachable / timeout | `E01` |
| TC02 | Kiểm tra cú pháp Nginx & rsyslog trên `rp01` | `sudo nginx -t && sudo rsyslogd -N1` | `syntax is ok`, `test is successful`, không có `error` | `E02` |
| TC03 | Tự động chuyển hướng HTTP sang HTTPS | `curl -I http://portal.corp.lab/` | Trả `HTTP/1.1 301` kèm `Location: https://portal.corp.lab/` | `E03` |
| TC04 | Kiểm tra chứng thư TLS nội bộ | `curl -Iv --cacert corp-ca.crt https://portal.corp.lab/` (hoặc `-kIv`) | Kết nối TLS thành công, đúng CN/SAN `portal.corp.lab` | `E04` |
| TC05 | Cân bằng tải giữa `be01` và `be02` | `for i in {1..6}; do curl -sk https://portal.corp.lab/ \| grep "Node:"; done` | Luân phiên hiển thị `be01` và `be02` | `E05` |
| TC06 | Truy vết `X-Request-ID` từ client xuống backend | `curl -ski -H "X-Request-ID: trace-01" https://portal.corp.lab/` | Response header và nội dung HTML đều có `trace-01` | `E06` |
| TC07 | Health check trên backend (chạy từ `rp01`) | `curl -s http://10.16.20.11:8080/health` | Trả JSON `{"status": "ok", "node": "be01", ...}` | `E07` |
| TC08 | Định tuyến đa dịch vụ (`api.corp.lab`) | `curl -sk https://api.corp.lab/` | Phản hồi đúng service API (port `8081` / `8082`) | `E08` |
| TC09 | Chặn truy cập trực tiếp backend / lỗi 50x khi tắt backend | Tắt `app.py` trên `be01`/`be02` rồi chạy `curl -ski https://portal.corp.lab/` | Trả trang lỗi `custom_50x.html` (HTTP 502/503) | `E09` |
| TC10 | Gom log tập trung trên `log01` (`10.16.20.20`) | `sudo ss -tlnp \| grep 514` và `tail -n 20 /var/log/central/rp01/*.log` | Thấy cổng 514 mở và log JSON chứa `request_id` khớp TC06 | `E10` |
| TC11 | Backup & rollback cấu hình trên `rp01` | `sudo bash scripts/backup-rollback.sh backup` | Tạo bản sao lưu cấu hình thành công | `E11` |
EOF
```
