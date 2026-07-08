#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="${ENV_FILE:-$ROOT_DIR/.env.local}"

if [[ -f "$ENV_FILE" ]]; then
  # shellcheck disable=SC1090
  source "$ENV_FILE"
fi

: "${REMOTE_USER:?Set REMOTE_USER in .env.local}"
: "${REMOTE_HOST:?Set REMOTE_HOST in .env.local}"
: "${REMOTE_PATH:?Set REMOTE_PATH in .env.local}"

SSH_KEY_PATH="${SSH_KEY_PATH:-$HOME/.ssh/id_ed25519}"
REMOTE_PORT="${REMOTE_PORT:-22}"

rsync -avz --delete \
  -e "ssh -i $SSH_KEY_PATH -p $REMOTE_PORT" \
  --exclude '.git/' \
  --exclude '.env.local' \
  --exclude 'backups/' \
  "$ROOT_DIR/" "$REMOTE_USER@$REMOTE_HOST:$REMOTE_PATH/"

echo "Synced repo to $REMOTE_USER@$REMOTE_HOST:$REMOTE_PATH over port $REMOTE_PORT"
