# 04. Serve vs Funnel

**Status: in progress** (finding documented, fix pending)

| | Serve | Funnel |
|---|---|---|
| Reachable from | Your tailnet only | The public internet |
| TLS | Automatic Tailscale certificate | Automatic Tailscale certificate |
| Typical use | Internal dashboards, admin UIs | Webhooks, public demos |
| Risk | Low | Anyone can reach it |

## Finding

The admin console showed a Funnel badge on `vm-101`, so I checked what it exposed:

```
$ tailscale funnel status

# Funnel on:
#     - https://<node>.<tailnet>.<domain>

https://<node>.<tailnet>.<domain> (Funnel on)
|-- / proxy http://127.0.0.1:5678
```

(Hostname redacted. Screenshot: `docs/images/funnel-status-before.png`, to be added with the hostname blurred.)

Port 5678 is n8n's default port. The proxied path is `/`, so the **whole n8n application**, including its login page and editor, was reachable from the public internet, not just a webhook endpoint.

## Why that matters

- Anyone can load the login page and try credentials.
- A Funnel hostname is not secret. Its HTTPS certificate is logged publicly, so it can be discovered without anyone being told the URL.
- An exposed automation tool with credentials stored in it (Proxmox API token, Telegram token) is a high-value target.

## Fix

Two cases:

**A. A public endpoint is genuinely needed** (for example, a bot webhook that an external service calls). Expose only that path, not `/`:

```bash
tailscale funnel reset
tailscale funnel --bg --set-path /webhook 5678     # confirm flags with: tailscale funnel --help
```

**B. It was only for my own remote access.** Funnel is the wrong tool. Use Serve, which is tailnet-only:

```bash
tailscale funnel reset
tailscale serve --bg 5678
```

My ACLs already let `tag:pc` and `tag:phone` reach port 5678 on servers, so nothing else is needed.

## Verification (after the fix)

From a phone on **mobile data, with Tailscale turned off**:

- The n8n editor path (`/`) should not load.
- If case A: the webhook path should still answer.

From a phone on the tailnet:

- n8n should still load over the tailnet.

## Policy side

Funnel needs the `funnel` node attribute for the node. In `policy/policy.hujson` it is granted to `tag:server`. If Funnel is not needed (case B), remove that block so it cannot be re-enabled by accident.

## Also do regardless

- Strong, unique password on the n8n owner account.
- Keep n8n updated.
- Never put webhook URLs or tokens in the repo.
