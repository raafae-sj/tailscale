# 04. Serve vs Funnel

**Status: in progress** (audit what Funnel exposes on vm-101)

| | Serve | Funnel |
|---|---|---|
| Reachable from | Your tailnet only | The public internet |
| TLS | Automatic Tailscale certificate | Automatic Tailscale certificate |
| Typical use | Internal dashboards, admin UIs | Webhooks, public demos |
| Risk | Low | Anyone can reach it |

## Why it matters here

`vm-101` shows a Funnel badge in the machines list, so something on it may be reachable from the public internet. A legitimate reason would be a webhook endpoint, such as a bot webhook that needs a public HTTPS URL. If there is no such reason, Funnel should be off.

## Audit

```bash
tailscale funnel status
tailscale serve status
```

`scripts/audit.sh` runs both.

## Decide

| Question | Answer |
|---|---|
| What does Funnel serve on vm-101? | _fill in_ |
| Does it need to be public? | _fill in_ |
| Is it authenticated and rate limited? | _fill in_ |
| Could it be Serve instead? | _fill in_ |

## Commands

```bash
# Tailnet-only
tailscale serve --bg 5678

# Public (allowed ports: 443, 8443, 10000)
tailscale funnel --bg 5678

# Turn things off
tailscale funnel reset
tailscale serve reset
```

## Policy side

Funnel needs the `funnel` node attribute for the node. In `policy/policy.hujson` it is granted to `tag:server`. If you do not need Funnel, remove that block.
