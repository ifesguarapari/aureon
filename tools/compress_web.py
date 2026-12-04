"""Pré-compressão determinística para hosts estáticos com Content-Encoding: gzip."""

from pathlib import Path
import gzip

root = Path("builds/web")
original = compressed = 0
for path in sorted(root.iterdir()):
    if path.suffix in {".wasm", ".pck", ".js"}:
        data = path.read_bytes()
        packed = gzip.compress(data, compresslevel=9, mtime=0)
        path.with_suffix(path.suffix + ".gz").write_bytes(packed)
        original += len(data)
        compressed += len(packed)
print(f"Payload Web (wasm/pck/js): {original / 1048576:.2f} → {compressed / 1048576:.2f} MiB gzip")
