#!/usr/bin/env bash
# Starts Ollama and Open WebUI with all data on the /workspace volume.
# Paths are set here on purpose: template variables or a leftover start command cannot override them.
set -uo pipefail

VOLUME=/workspace
export DATA_DIR="$VOLUME/open-webui"
export OLLAMA_MODELS="$VOLUME/ollama/models"
export OLLAMA_HOST=127.0.0.1:11434
export OLLAMA_BASE_URL=http://127.0.0.1:11434
unset DATABASE_URL
export USE_OLLAMA_DOCKER=false   # Ollama is started below instead

echo "=== CUSTOM IMAGE v1 ==="
mountpoint -q "$VOLUME" || echo "WARNING: no volume is mounted at $VOLUME. Data WILL BE LOST when this pod stops."

if ! mkdir -p "$DATA_DIR" "$OLLAMA_MODELS" || ! touch "$DATA_DIR/.write-test"; then
  echo "ERROR: cannot write to $VOLUME. Check the network volume."
  df -h "$VOLUME"; ls -ld "$VOLUME"
  sleep 30; exit 1
fi
rm -f "$DATA_DIR/.write-test"
echo "Storage OK:"; df -h "$VOLUME"

# Keep one login key on the volume if the template does not supply one
if [ -z "${WEBUI_SECRET_KEY:-}" ]; then
  export WEBUI_SECRET_KEY_FILE="$DATA_DIR/.webui_secret_key"
  umask_old=$(umask); umask 077; touch "$WEBUI_SECRET_KEY_FILE"
  [ -s "$WEBUI_SECRET_KEY_FILE" ] || head -c 32 /dev/urandom | base64 > "$WEBUI_SECRET_KEY_FILE"
  umask "$umask_old"
fi

ollama serve &
cd /app/backend && exec bash start.sh
