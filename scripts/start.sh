#!/usr/bin/env bash
# Starts the web UI from the project's virtual environment.
# Usage: ./scripts/start.sh      then open http://127.0.0.1:7860
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
if [ ! -x "$ROOT/.venv/bin/python" ]; then
    echo "No virtual environment found. Run these first:"
    echo "  python3 -m venv .venv && .venv/bin/pip install -r requirements.txt"
    exit 1
fi
cd "$ROOT/app"
exec "$ROOT/.venv/bin/python" app.py
