#!/usr/bin/env bash
# Check which TCP ports on a host are reachable from here.
# Usage: ./test-access.sh <host-or-tailscale-ip> <port> [<port> ...]
set -uo pipefail

if [ "$#" -lt 2 ]; then
  echo "Usage: $0 <host> <port> [<port> ...]" >&2
  exit 2
fi

host="$1"; shift
for port in "$@"; do
  if timeout 3 bash -c "</dev/tcp/${host}/${port}" 2>/dev/null; then
    echo "OPEN     ${host}:${port}"
  else
    echo "BLOCKED  ${host}:${port}"
  fi
done
