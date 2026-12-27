#!/usr/bin/env bash
# Scan the repo for things that should never be published.
# Exit code 1 if anything is found.
set -uo pipefail
cd "$(dirname "$0")/.."

PATTERN='tskey-[a-z]+-[A-Za-z0-9]+|[A-Za-z0-9._%+-]+@([A-Za-z0-9-]+\.)+[A-Za-z]{2,}|\.ts\.net|\b100\.(6[4-9]|[7-9][0-9]|1[01][0-9]|12[0-7])\.[0-9]+\.[0-9]+'

if grep -rInE "$PATTERN" --exclude-dir=.git --exclude-dir=.terraform --exclude=redact-check.sh .; then
  echo
  echo "Potential leak(s) found above. Redact before committing." >&2
  exit 1
fi
echo "redact-check: clean"
