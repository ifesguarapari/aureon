"""Valida a configuração e a fronteira local do projeto, sem abrir o editor."""

from pathlib import Path
import re
import json
from hashlib import sha256
import tomllib
import struct
import wave
from xml.etree import ElementTree
import yaml
from import_transactions import convert, DEST

ROOT = Path(__file__).resolve().parents[1]
errors = []
if json.loads(DEST.read_text()) != convert():
    errors.append("Catálogo diverge das 120 linhas do XLSX original")
for path in list(ROOT.glob("*.toml")):
    tomllib.loads(path.read_text())
for path in [ROOT / ".pre-commit-config.yaml", *ROOT.glob(".github/workflows/*.yml")]:
    if path.exists():
        yaml.safe_load(path.read_text())
for path in ROOT.glob("assets/art/*.svg"):
    ElementTree.parse(path)
manifest = json.loads((ROOT / ".specify/integrations/codex.manifest.json").read_text())
for filename, expected in manifest["files"].items():
    path = ROOT / filename
    if not path.is_file() or sha256(path.read_bytes()).hexdigest() != expected:
        errors.append(f"Integração Codex ausente ou divergente do manifesto: {filename}")
project = (ROOT / "project.godot").read_text()
config = tomllib.loads((ROOT / "pyproject.toml").read_text())
version = config["tool"]["commitizen"]["version"]
if not re.fullmatch(r"\d+\.\d+\.\d+(?:-[\w.-]+)?", version):
    errors.append("Versão inválida para SemVer")
if f'config/version="{version}"' not in project:
    errors.append("project.godot diverge da versão do Commitizen")
if 'renderer/rendering_method="gl_compatibility"' not in project:
    errors.append("Compatibility é obrigatório")
if "variant/thread_support=false" not in (ROOT / "export_presets.cfg").read_text():
    errors.append("Web precisa ser exportada sem threads")
for path in ROOT.glob("scripts/**/*.gd"):
    content = path.read_text()
    if re.search(
        r"\b(HTTPRequest|HTTPClient|WebSocketPeer|WebRTCPeerConnection|TCPServer|ENetMultiplayerPeer)\b",
        content,
    ):
        errors.append(f"Interface de rede em {path.relative_to(ROOT)}")
    if re.search(r"\b(fetch|XMLHttpRequest|WebSocket)\s*\(", content):
        errors.append(f"API de rede JavaScript em {path.relative_to(ROOT)}")
for folder in ["docs", "specs"]:
    for path in ROOT.glob(f"{folder}/**/*.md"):
        text = path.read_text()
        if text.count("```") % 2:
            errors.append(f"Bloco Markdown não fechado: {path}")
        if any(line.rstrip() != line for line in text.splitlines()):
            errors.append(f"Espaço no fim da linha: {path}")
        if not text.endswith("\n"):
            errors.append(f"Falta newline: {path}")
for path in ROOT.glob("assets/audio/*.wav"):
    with wave.open(str(path)) as audio:
        data = audio.readframes(audio.getnframes())
        samples = struct.unpack("<" + "h" * (len(data) // 2), data)
        if audio.getframerate() != 22050 or audio.getnchannels() != 1:
            errors.append(f"Formato WAV inesperado: {path}")
        if not samples or not 0 < max(map(abs, samples)) < 32767:
            errors.append(f"Sinal vazio ou clipping: {path}")
for path in [ROOT / "data/balance.tres"]:
    if "script = ExtResource" not in path.read_text():
        errors.append("Balance Resource inválido")
if errors:
    raise SystemExit("\n".join(errors))
print("Configurações, SVGs, YAML, TOML, Markdown, SemVer e fronteira local: OK")
