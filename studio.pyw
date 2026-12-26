"""Serve only the compiled Flutter gallery on loopback."""
import sys, webbrowser, urllib.request, time
from pathlib import Path
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
root=Path(__file__).resolve().parent/'example'/'build'/'web'
url='http://127.0.0.1:18792/studio.html'
class Handler(SimpleHTTPRequestHandler):
    def __init__(self,*a,**kw):
        super().__init__(*a,directory=str(root),**kw)
    def list_directory(self):
        self.send_error(404)
    def log_message(self,*args):pass
    def end_headers(self):
        self.send_header("Cache-Control","no-cache")
        super().end_headers()

if not (root/'studio.html').exists():raise SystemExit('Build the studio first')
try:
    http=ThreadingHTTPServer(('127.0.0.1',18792),Handler)
except OSError:
    with urllib.request.build_opener(urllib.request.ProxyHandler({})).open(url,timeout=3) as r:
        if r.read(1024)!=(root/'studio.html').read_bytes()[:1024]:raise
    http=None
if '--serve' not in sys.argv:webbrowser.open(url)
if http:http.serve_forever()
