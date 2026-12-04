"""Servidor de teste local; não faz parte do jogo exportado."""

import argparse
from pathlib import Path
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer


class CompressedHandler(SimpleHTTPRequestHandler):
    def send_head(self):
        path = self.translate_path(self.path)
        if "gzip" in self.headers.get("Accept-Encoding", ""):
            packed = Path(path + ".gz")
            if packed.is_file() and Path(path).suffix in {".wasm", ".pck", ".js"}:
                self.send_response(200)
                self.send_header("Content-Type", self.guess_type(path))
                self.send_header("Content-Encoding", "gzip")
                self.send_header("Vary", "Accept-Encoding")
                self.send_header("Content-Length", str(packed.stat().st_size))
                self.end_headers()
                return packed.open("rb")
        return super().send_head()


parser = argparse.ArgumentParser()
parser.add_argument("--port", type=int, default=8060)
parser.add_argument("--directory", default="builds/web")
args = parser.parse_args()
handler = partial(CompressedHandler, directory=args.directory)
server = ThreadingHTTPServer(("127.0.0.1", args.port), handler)
print(f"Aureon: http://127.0.0.1:{args.port}", flush=True)
server.serve_forever()
