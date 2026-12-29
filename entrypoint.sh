#!/bin/sh
# Render config from env vars, then start the core.
# Required: UUID
# Optional: WSPATH (default /api), PORT (injected by the platform)
set -e

: "${UUID:?UUID env required}"
: "${WSPATH:=/api}"
: "${PORT:=8080}"
export UUID WSPATH PORT

# Strip stray CR in case the platform pasted variables with CRLF
UUID=$(printf '%s' "$UUID" | tr -d '\r')
WSPATH=$(printf '%s' "$WSPATH" | tr -d '\r')
PORT=$(printf '%s' "$PORT" | tr -d '\r')

envsubst '${UUID} ${WSPATH} ${PORT}' \
  < /usr/local/etc/node/config.template.json \
  > /usr/local/etc/node/config.json

# Pre-flight: the rendered config must be valid JSON, otherwise exit so the platform log shows it
/usr/local/bin/xray run -test -config /usr/local/etc/node/config.json || {
  echo "FATAL: rendered config invalid"; cat /usr/local/etc/node/config.json; exit 1;
}

exec /usr/local/bin/xray run -config /usr/local/etc/node/config.json
