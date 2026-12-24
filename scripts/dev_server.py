#!/usr/bin/env python3
"""本地开发静态服务器：为 .txt / .json / .md / .html 显式附带 charset=utf-8，彻底解决浏览器打开中文纯文本乱码。"""

from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
import os

ROOT = Path(__file__).resolve().parent.parent
PORT = 8765


class Utf8Handler(SimpleHTTPRequestHandler):
    def guess_type(self, path):
        ctype = super().guess_type(path)
        if ctype in ("text/plain", "text/html", "text/css", "text/markdown", "application/json", "text/javascript", "application/javascript"):
            return f"{ctype}; charset=utf-8"
        if path.endswith(".md"):
            return "text/markdown; charset=utf-8"
        return ctype

    def end_headers(self):
        self.send_header("Cache-Control", "no-store, no-cache, must-revalidate")
        super().end_headers()


if __name__ == "__main__":
    os.chdir(ROOT)
    server = ThreadingHTTPServer(("0.0.0.0", PORT), Utf8Handler)
    print(f"Serving {ROOT} at http://localhost:{PORT} (UTF-8, no-cache)")
    server.serve_forever()
