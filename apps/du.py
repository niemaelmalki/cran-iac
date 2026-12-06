import os
import urllib.request
from http.server import BaseHTTPRequestHandler, HTTPServer

CU_HOST = os.environ.get("CU_HOST", "cran-cu")

class Handler(BaseHTTPRequestHandler):
    def do_POST(self):
        length = int(self.headers.get("Content-Length", 0))
        data = self.rfile.read(length).decode()
        print(f"[DU] reçu : {data}", flush=True)
        try:
            req = urllib.request.Request(
                f"http://{CU_HOST}:8080",
                data=f"DU:{data}".encode(),
                method="POST",
            )
            urllib.request.urlopen(req, timeout=3)
        except Exception as e:
            print(f"[DU] erreur vers CU : {e}", flush=True)
        self.send_response(200)
        self.end_headers()
        self.wfile.write(b"OK")

    def do_GET(self):
        self.send_response(200)
        self.end_headers()
        self.wfile.write(b"DU actif")

    def log_message(self, *args):
        pass

if __name__ == "__main__":
    print("[DU] démarrage sur le port 8080", flush=True)
    HTTPServer(("0.0.0.0", 8080), Handler).serve_forever()
