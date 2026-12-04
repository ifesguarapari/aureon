#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
"$GODOT" --version | rg '^4\.7\.2\.'
mkdir -p builds/web
mkdir -p .test-results
"$GODOT" --headless --path . --export-release Web builds/web/index.html 2>&1 | tee .test-results/export.log
if rg -q 'SCRIPT ERROR:|ERROR:' .test-results/export.log; then
    exit 1
fi
python3 tools/compress_web.py
mkdir -p builds/web/LICENSES
cp LICENSE builds/web/LICENSES/aureon-MIT.txt
cp CREDITS.md builds/web/CREDITS.md
cp assets/fonts/LICENSE.txt builds/web/LICENSES/dejavu.txt
