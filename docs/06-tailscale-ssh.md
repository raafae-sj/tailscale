# 06. Tailscale SSH

> Plan only. If you have already done this, replace the plan with what was actually done, what broke and how you verified it.

**Status: not yet documented**

## Goal

Replace SSH keys and open SSH ports with identity-based SSH, with re-authentication required for sensitive hosts.

## Enable on a server

```bash
sudo tailscale set --ssh
```

## Policy

Add an `ssh` section to `policy/policy.hujson`:

```json
"ssh": [
  {
    "action": "check",
    "src":    ["tag:pc"],
    "dst":    ["tag:server"],
    "users":  ["autogroup:nonroot"]
  }
]
```

`check` forces recent re-authentication. `accept` does not.

## Things to document

- Before and after attack surface (listening ports, key management).
- What happens to an existing SSH session when the policy changes.
- Session recording, if available on the plan in use.
- Why `root` is, or is not, allowed.
