#!/bin/sh
set -eu

: "${OPENCODE_PASSWORD:?OPENCODE_PASSWORD is required}"

# OpenTunnel remote pairing is provided by OpenCode's background service.
# Keep the service bound to loopback; the tunnel handles remote reachability.
opencode service set hostname 127.0.0.1
opencode service set port 4096
opencode service set password "$OPENCODE_PASSWORD"
opencode service start

# Keep the container alive while the OpenCode service runs in the background.
exec tail -f /dev/null
