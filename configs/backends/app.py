import os
import json
from datetime import datetime, timezone
from http.server import BaseHTTPRequestHandler, HTTPServer

NODE_NAME = os.getenv("NODE_NAME", "be01")
APP_NAME = os.getenv("APP_NAME", "Portal")
PORT = int(os.getenv("PORT", "8080"))


class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        req_id = self.headers.get("X-Request-ID", "none")
        now_iso = datetime.now(timezone.utc).isoformat()

        if self.path == "/health":
            payload = {"status": "ok", "node": NODE_NAME, "app": APP_NAME, "port": PORT}
            self.send_response(200)
            self.send_header("Content-Type", "application/json")
            self.send_header("X-Request-ID", req_id)
            self.end_headers()
            self.wfile.write(json.dumps(payload).encode("utf-8"))
            return

        # Log JSON ra stdout/journald de doi chieu X-Request-ID voi rp01 va log01
        print(json.dumps({
            "time": now_iso,
            "node": NODE_NAME,
            "app": APP_NAME,
            "port": PORT,
            "path": self.path,
            "client_ip": self.headers.get("X-Real-IP", self.client_address[0]),
            "forwarded_for": self.headers.get("X-Forwarded-For", ""),
            "request_id": req_id
        }), flush=True)

        body = f"""<!doctype html>
<html lang="vi">
<head>
  <meta charset="utf-8">
  <title>{APP_NAME} - {NODE_NAME}</title>
</head>
<body style="font-family:sans-serif;padding:40px;">
  <h2>{APP_NAME} — Node: {NODE_NAME}</h2>
  <p>Port: <b>{PORT}</b></p>
  <p>Path: <b>{self.path}</b></p>
  <p>X-Request-ID: <code>{req_id}</code></p>
  <p>Time (UTC): {now_iso}</p>
</body>
</html>"""
        self.send_response(200)
        self.send_header("Content-Type", "text/html; charset=utf-8")
        self.send_header("X-Request-ID", req_id)
        self.end_headers()
        self.wfile.write(body.encode("utf-8"))

    def log_message(self, format, *args):
        # Tat log mac dinh cua BaseHTTPRequestHandler cho gon, chi dung log JSON o tren
        return


if __name__ == "__main__":
    print(f"[INFO] Starting {APP_NAME} on {NODE_NAME}:{PORT}", flush=True)
    HTTPServer(("0.0.0.0", PORT), Handler).serve_forever()