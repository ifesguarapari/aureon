#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p .tools/templates
curl --fail --location --retry 2 https://github.com/godotengine/godot/releases/download/4.7.2-stable/Godot_v4.7.2-stable_export_templates.tpz -o .tools/templates/godot-4.7.2.tpz
printf '%s  %s\n' 'f298490b8d44d934be425a5a65a51bf15f422428b229a06a6e11d9ffea248011' '.tools/templates/godot-4.7.2.tpz' | sha256sum --check
python3 - <<'PY'
from pathlib import Path
from zipfile import ZipFile
with ZipFile('.tools/templates/godot-4.7.2.tpz') as archive:
    for name in ['web_nothreads_release.zip', 'web_nothreads_debug.zip']:
        Path('.tools/templates', name).write_bytes(archive.read('templates/' + name))
PY
