#!/usr/bin/env bash
# Builds the three specialist assistants from their Modelfiles.
# Usage: ./scripts/create_models.sh            (uses qwen3.5:9b)
#        BASE_MODEL=gemma4:12b ./scripts/create_models.sh
set -euo pipefail

BASE_MODEL="${BASE_MODEL:-qwen3.5:9b}"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
MODELFILE_DIR="$SCRIPT_DIR/../modelfiles"

echo "Pulling base model: $BASE_MODEL"
ollama pull "$BASE_MODEL"

for name in sec-vuln-reviewer sec-ir-expert sec-code-reviewer; do
    tmp="$(mktemp)"
    # Swap the FROM line so the same Modelfiles work with any base model.
    sed "s|^FROM .*|FROM ${BASE_MODEL}|" "$MODELFILE_DIR/$name.Modelfile" > "$tmp"
    echo "Creating $name"
    ollama create "$name" -f "$tmp"
    rm -f "$tmp"
done

ollama list
