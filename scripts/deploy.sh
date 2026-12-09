#!/usr/bin/env bash
# Trigger a Coolify redeploy (pulls latest `main` from GitHub).
# APP_UUID: website (default), indo-api 95n9hpcv1syvndw2afkbiws3, indo-app aynaxlff6zim3nl9yumxmc6p,
# indo-camera uol8trbozlio0easkbnpymqr.
# Token: $COOLIFY_TOKEN, or the file at $COOLIFY_TOKEN_FILE. Never commit the token.
set -euo pipefail

COOLIFY_URL="${COOLIFY_URL:-https://panel.indo.uz}"
APP_UUID="${APP_UUID:-st6bqxapfklp7iaax7nbgghz}"

if [ -z "${COOLIFY_TOKEN:-}" ]; then
  if [ -n "${COOLIFY_TOKEN_FILE:-}" ] && [ -f "$COOLIFY_TOKEN_FILE" ]; then
    COOLIFY_TOKEN="$(tr -d '\n' < "$COOLIFY_TOKEN_FILE")"
  else
    echo "Set COOLIFY_TOKEN or COOLIFY_TOKEN_FILE" >&2
    exit 1
  fi
fi

curl -fsS -X POST -H "Authorization: Bearer $COOLIFY_TOKEN" \
  "$COOLIFY_URL/api/v1/deploy?uuid=$APP_UUID&force=false"
echo
