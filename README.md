# tailscale

**Tailscale beyond the VPN: access control, exit nodes, public exposure and automation for a Proxmox homelab.**

This repo documents how I run Tailscale across my homelab, including the decisions, the mistakes and the trade-offs. It is not a "how to install Tailscale" guide. The focus is on the parts most people skip: tags, least-privilege ACLs, policy as code, Serve vs Funnel, and automating the tailnet.

> Status: work in progress. "Done" means I have run it and checked it. "Not yet documented" means the write-up is missing, not that the work has not been done.

## Why this exists

My Proxmox host sits on a home LAN, and I wanted secure access to it, to a Docker/n8n VM and to the services around it from my phone and PC without opening ports on my router. A flat tailnet where every device can reach every other device works, but it is the wrong default. If a phone is lost or a server is compromised, nothing limits the damage.

So the goal is a tailnet where each device can reach only what it needs.

## Architecture

```mermaid
flowchart LR
  subgraph Tailnet
    PC["tag:pc<br/>Windows 11"]
    PH["tag:phone<br/>iPhones"]
    PVE["tag:server<br/>Proxmox host<br/>(exit node)"]
    VM["tag:server, tag:exit<br/>vm-101 (Debian, Docker/n8n)<br/>(Serve only)"]
  end
  PC -- "22, 443, 8006, 5678" --> PVE
  PC -- "22, 443, 8006, 5678" --> VM
  PH -- "443, 8006" --> PVE
  PH -- "443, 8006" --> VM
  VM <-- "server to server" --> PVE
  Internet((Public internet)) -. "no Funnel" .-> VM
```

The ports are my assumptions about what I run. Edit them in `policy/policy.hujson` to match your setup.

## Device inventory

| Role | Tag | OS | Notes |
|---|---|---|---|
| Proxmox host | `tag:server` | Linux (pve kernel) | Also an exit node |
| `vm-101` (Docker/n8n) | `tag:server`, `tag:exit` | Debian 13 | Serve only (Funnel removed, see [docs/04](docs/04-serve-vs-funnel.md)) |
| Windows PC | `tag:pc` | Windows 11 | Admin workstation |
| Phones | `tag:phone` | iOS | Web UIs only, no SSH |

<img width="1596" height="833" alt="image" src="https://github.com/user-attachments/assets/b4e55708-0ee6-46ae-b11c-f9170be53d75" />


## Status

| # | Topic | Status | Doc |
|---|---|---|---|
| 1 | Tailnet across Proxmox, VM, PC, phones | Done | [01](docs/01-overview.md) |
| 2 | Tags and least-privilege ACLs | In progress (tags applied, policy written, test results pending) | [02](docs/02-tags-and-acls.md) |
| 3 | Exit node | Done (enabled on the Proxmox host, visible in the admin console) | [03](docs/03-exit-node.md) |
| 4 | Serve vs Funnel | In progress (Funnel audited; change to Serve only prepared, awaiting approval) | [04](docs/04-serve-vs-funnel.md) |
| 5 | Subnet router + remote Proxmox access | Not yet documented | [05](docs/05-subnet-router.md) |
| 6 | Tailscale SSH | Not yet documented | [06](docs/06-tailscale-ssh.md) |
| 7 | CI/CD with ephemeral nodes | Not yet documented | [07](docs/07-ci-cd-ephemeral-nodes.md) |
| 8 | Terraform for the tailnet | Not yet documented (untested starter in [terraform/](terraform)) | [08](docs/08-terraform.md) |
| 9 | Monitoring through R.F.X. (n8n + Telegram) | Not yet documented | [09](docs/09-monitoring-rfx.md) |

## Repo layout

```
policy/        ACL policy files: the original allow-all and the current least-privilege policy
docs/          One write-up per topic, plus lessons learned and security notes
scripts/       Audit, access-test and leak-check helpers
terraform/     Starter config to manage the tailnet as code (untested)
.github/       CI: leak check and ACL tests on pull requests
```

## Quick start

1. Keep `policy/before-allow-all.hujson` as the baseline: it is what a new tailnet starts with.
2. In the Tailscale admin console, tag your devices to match the inventory above.
3. Edit the ports in `policy/policy.hujson`, paste it into **Access controls**, and save. The `tests` block runs on save and rejects the policy if any test fails.
4. Run through the test matrix in [docs/02](docs/02-tags-and-acls.md) from each device.
5. Run `scripts/audit.sh` on each server to see what it is exposing.

## Security and redaction

No auth keys, tailnet name, public IPs or email addresses belong in this repo. `scripts/redact-check.sh` scans for them, CI runs it, and `scripts/install-hooks.sh` installs it as a pre-commit hook. See [docs/security-notes.md](docs/security-notes.md).

## Lessons learned

See [docs/lessons-learned.md](docs/lessons-learned.md). It includes the mistakes, not just the final config.

## Author

Raafae Saeed-Jaan. Part of my wider homelab and automation work (Proxmox, n8n, R.F.X.). Contact: open an issue on this repository.
