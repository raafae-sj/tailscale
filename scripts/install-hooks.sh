#!/usr/bin/env bash
# Install a pre-commit hook that runs the leak check.
set -euo pipefail
cd "$(dirname "$0")/.."

hook=".git/hooks/pre-commit"
cat > "$hook" <<'__HOOK__'
#!/usr/bin/env bash
bash scripts/redact-check.sh
__HOOK__
chmod +x "$hook"
echo "Installed $hook"
