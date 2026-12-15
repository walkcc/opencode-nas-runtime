#!/bin/sh
set -eu

tools="
bash git ssh curl wget jq yq rg fd
ip ping dig mtr tcpdump nmap nc
node npm pnpm python3 uv
gh rsync tmux docker
"

failed=0
for tool in $tools; do
  if command -v "$tool" >/dev/null 2>&1; then
    printf 'OK   %-12s %s\n' "$tool" "$(command -v "$tool")"
  else
    printf 'MISS %s\n' "$tool"
    failed=1
  fi
done

exit "$failed"
