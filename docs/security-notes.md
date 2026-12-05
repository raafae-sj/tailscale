# Security notes

## Never commit

- Auth keys (they start with `tskey-`) or OAuth client secrets
- Your tailnet name or MagicDNS domain
- Your public IP address
- Email addresses and MAC addresses
- Terraform state or `.tfvars` files

Tailscale `100.x.y.z` addresses and private LAN addresses are lower risk, but use placeholders in docs anyway.

## Screenshots

- Blur with a solid box. Light pixelation can sometimes be reversed.
- Check the browser tab bar and URL bar before publishing.
- Keep unredacted originals out of the repo (`docs/images/raw/` is git-ignored).

## Guardrails in this repo

- `scripts/redact-check.sh` scans for common leaks.
- `scripts/install-hooks.sh` runs it before every commit.
- CI runs it on every push and pull request.

## If a key leaks

1. Revoke it in the admin console immediately.
2. Remove any node that joined with it.
3. Rewrite git history or rotate and treat the old value as public. Deleting the file in a new commit is not enough.

## Funnel

Anything exposed with Funnel is on the public internet. See [04](04-serve-vs-funnel.md).
