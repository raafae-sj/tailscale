#!/usr/bin/env bash
# Run on a tailnet node to see what it exposes. Output may contain
# identifiers, so redact before sharing it anywhere.
set -uo pipefail

echo "== Tailscale status =="
tailscale status || true

echo
echo "== Funnel (PUBLIC exposure) =="
tailscale funnel status || true

echo
echo "== Serve (tailnet-only exposure) =="
tailscale serve status || true

echo
echo "== Exit node / route preferences on this node =="
tailscale debug prefs 2>/dev/null | grep -Ei 'exit|advertise|ssh' || echo "(none found)"

echo
echo "== Listening TCP ports =="
(ss -tlnp 2>/dev/null || netstat -tln 2>/dev/null) || echo "(ss/netstat unavailable)"
