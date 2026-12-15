#!/bin/sh
set -eu

: "${OPENCODE_PASSWORD:?OPENCODE_PASSWORD is required}"
curl --fail --silent --show-error \
  --user "opencode:${OPENCODE_PASSWORD}" \
  http://127.0.0.1:4096/global/health >/dev/null
