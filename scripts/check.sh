#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
export PATH="$PWD/.venv/bin:$PATH"
aureon_check_root="$(mktemp -d "${TMPDIR:-/tmp}/aureon-check.XXXXXX")"
export XDG_DATA_HOME="$aureon_check_root/data"
export XDG_CONFIG_HOME="$aureon_check_root/config"
export XDG_CACHE_HOME="$aureon_check_root/cache"
GODOT="${GODOT:-godot}"
"$GODOT" --version | rg '^4\.7\.2\.'
python3 tools/validate_project.py
python3 tools/import_transactions.py --check
gdformat --check scripts tests
gdlint scripts tests
ruff check tools tests
ruff format --check tools tests
python3 -m unittest discover -s tests -p 'test_release.py'
# O Godot pode retornar zero após certos erros de script; validar também o log.
run_godot() {
    local phase="$1"
    shift
    mkdir -p .test-results
    timeout 60s "$GODOT" "$@" 2>&1 | tee ".test-results/$phase.log"
    if rg -q 'SCRIPT ERROR:|ERROR:' ".test-results/$phase.log"; then
        return 1
    fi
}
run_godot import --headless --path . --import
run_godot domain --headless --path . --script tests/test_domain.gd
run_godot persistence --headless --path . --script tests/test_persistence.gd
run_godot spawn --headless --path . --script tests/test_spawn.gd
run_godot fixtures --headless --path . --script tests/build_web_fixtures.gd
run_godot boot --headless --path . --quit-after 120
