#!/usr/bin/env bash
set -euo pipefail

ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
PYTHON=${PYTHON:-python3}
VENV_DIR=${VENV_DIR:-"$ROOT/.venv"}
REQUIREMENTS_FILE=${REQUIREMENTS_FILE:-"$ROOT/requirements.lock.txt"}

if [[ ! -x "$VENV_DIR/bin/python" ]]; then
  "$PYTHON" -m venv "$VENV_DIR"
fi

if [[ ! -f "$REQUIREMENTS_FILE" ]]; then
  REQUIREMENTS_FILE="$ROOT/requirements.txt"
fi

"$VENV_DIR/bin/python" -m pip install \
  --disable-pip-version-check \
  --requirement "$REQUIREMENTS_FILE"

"$VENV_DIR/bin/python" "$ROOT/scripts/sanitize_snapshots.py"
"$VENV_DIR/bin/python" "$ROOT/scripts/build_catalog.py"
"$VENV_DIR/bin/python" "$ROOT/scripts/validate_catalog.py"
"$VENV_DIR/bin/python" "$ROOT/scripts/render_markdown.py"
"$VENV_DIR/bin/python" -m unittest discover -s "$ROOT/tests" -v

SITE_URL=${SITE_URL:-https://example.invalid/} \
  "$VENV_DIR/bin/python" -m mkdocs build \
    --clean \
    --strict \
    --config-file "$ROOT/mkdocs.yml"

printf 'BUILD_OK site=%s\n' "$ROOT/site"
