#!/bin/sh
set -eu

OWNER_KEY_FILE="${MIKA_OWNER_KEY_FILE:-/data/owner-key}"

if [ -n "${MIKA_OWNER_KEY:-}" ]; then
  if [ ! -f "$OWNER_KEY_FILE" ] || [ "${MIKA_OVERWRITE_OWNER_KEY:-false}" = "true" ]; then
    mkdir -p "$(dirname "$OWNER_KEY_FILE")"
    umask 077
    printf '%s\n' "$MIKA_OWNER_KEY" > "$OWNER_KEY_FILE"
    chmod 600 "$OWNER_KEY_FILE"
  fi
fi

exec /mika-relay "$@"