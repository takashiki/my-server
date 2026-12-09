#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
host=${1:-cvm-lh}
ssh "$host" 'set -eu; file=$(mktemp /usr/local/sbin/.caddy-apply.XXXXXX); cat > "$file"; bash -n "$file"; chmod 755 "$file"; mv -f "$file" /usr/local/sbin/caddy-apply' < caddy/apply
ssh "$host" /usr/local/sbin/caddy-apply global < caddy/Caddyfile
