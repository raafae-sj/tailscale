# 08. Terraform

> Plan only. If you have already done this, replace the plan with what was actually done, what broke and how you verified it.

**Status: not yet documented.** A starter config is in [`terraform/`](../terraform) and is **untested**.

## Goal

Manage the tailnet (ACLs, DNS, keys) as code, with review through pull requests.

## Plan

1. Use the Tailscale Terraform provider with an OAuth client (credentials from environment variables, never from files).
2. Start with a single `tailscale_acl` resource that reads `policy/policy.hujson`.
3. Add DNS settings and keys later.
4. Keep state out of git (see `.gitignore`).

## Things to document

- Terraform vs the GitOps ACL action: when each makes sense.
- How state is stored and protected.
- What happens when someone edits the policy in the console instead of in git (drift).
