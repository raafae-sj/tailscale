# 04. Serve vs Funnel

**Status: in progress** — Funnel finding documented. The change to Serve only is prepared in `policy/policy.hujson` and in this doc, and is **awaiting approval**. The live tailnet and `vm-101` have not been changed yet.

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

## Does anything actually need a public endpoint?

Before choosing between Serve and Funnel, check whether any external service calls in:

- **Telegram** — n8n's Telegram Trigger can run on long polling, so the bot does not need an inbound public URL.
- **Proxmox API** — called from n8n to the Proxmox host on the LAN, outbound.
- **Tailscale API** (planned R.F.X. monitoring) — outbound from n8n.
- **No other service calling into n8n** is recorded in this repo or the homelab notes.

What I have not confirmed from here: whether any individual n8n workflow has a **Webhook** node enabled and an external caller. Check in n8n before applying the change (search the workflows for a Webhook node). If one exists, keep it tailnet-only if the caller can join the tailnet; only if a genuine external caller exists use case A below for that path alone.

## Decision

**Case B — nothing needs public access.** Switch n8n to Serve (tailnet only) and remove the Funnel grant from the policy.

### Proposed policy change (`policy/policy.hujson`)

- Delete the `nodeAttrs` block that gave the `funnel` attribute to `tag:server`. After this, no node can serve Funnel even if someone runs the command.
- Remove port `5678` (n8n) from the `tag:phone` rule: phones keep the Proxmox web UI (8006) and HTTPS (443), but not the n8n editor port.
- Tests added so the policy save fails if the phone rule is widened again or the PC loses n8n access:

```
{"src": "tag:pc",    "accept": ["tag:server:5678"]},
{"src": "tag:phone", "deny":   ["tag:server:5678"]},
```

- `tagOwners` stays `autogroup:admin`: only the tailnet admin can apply tags, so tagging stays the gate on who gets admin access.

Note: with Serve, n8n is served over HTTPS on port 443 of the node's tailnet name, and `tag:phone` can still reach 443. That is tailnet-only access, not public. If the n8n editor should be reachable from the PC only, remove 443 from the `tag:phone` rule too — check first what else on the server uses 443.

### Proposed change on `vm-101` (not applied yet)

```bash
# 1. See what is exposed now
tailscale funnel status
tailscale serve status

# 2. Turn Funnel off and serve n8n to the tailnet only
tailscale funnel reset
tailscale serve --bg 5678

# 3. Check: Serve on, Funnel off
tailscale serve status
tailscale funnel status
```

Then apply the policy from `policy/policy.hujson` in the admin console (**Access controls** → paste → save; the `tests` block runs on save).

## Target architecture (after the change)

```text
Public internet ──✗──> nothing on the tailnet (no Funnel)

Tailnet:
  tag:pc    ──> vm-101:443 (Tailscale Serve → n8n)   ssh 22, Proxmox 8006
  tag:pc    ──> Proxmox host:22, 443, 8006, 5678
  tag:phone ──> Proxmox host:443, 8006
  tag:phone ──> vm-101:443 (Serve → n8n, tailnet only)
  tag:server ──> tag:server:8006  (n8n → Proxmox API)
```

## Verification (after the change)

From a phone on **mobile data, with Tailscale turned off**:

- The n8n URL (both the old Funnel hostname and `https://<node>.<tailnet>.<domain>`) should not load.

From a phone or PC on the tailnet:

- `https://<node>.<tailnet>.<domain>` should still load n8n.
- `./scripts/test-access.sh <vm-ip> 5678` should be OPEN from the PC and BLOCKED from a phone.

## Rollback

If n8n turns out to need a public endpoint:

1. Re-add the funnel attribute to the one node that needs it in `policy/policy.hujson`.
2. `tailscale funnel --bg --set-path /webhook 5678` — expose only that path, never `/`.
3. Add that path to the verification list.

## Also do regardless

- Strong, unique password on the n8n owner account.
- Keep n8n updated.
- Never put webhook URLs or tokens in the repo.
- Audit with `tailscale funnel status` after any Serve/Funnel change; the badge in the admin console is easy to miss.
