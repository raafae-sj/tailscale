# 01. Overview

**Status: done**

## What is on the tailnet

| Device | Role | Tag |
|---|---|---|
| Proxmox host | Hypervisor, exit node | `tag:server` |
| `vm-101` | Debian 13 VM running Docker and n8n | `tag:server`, `tag:exit` |
| Windows 11 PC | Admin workstation | `tag:pc` |
| iPhones | Mobile access to web UIs | `tag:phone` |

## Starting point

A default tailnet: every device owned by my user, all traffic allowed between all devices (see `policy/before-allow-all.hujson`). It worked, but there was no segmentation at all.

## What I wanted

1. Reach Proxmox and n8n securely from anywhere, with no router port forwarding.
2. Limit what each class of device can reach.
3. Manage the policy in git, with tests.
4. Eventually automate the tailnet from n8n and CI.

## Conventions

- Tags describe **role**, not person: `tag:server`, `tag:phone`, `tag:pc`, `tag:exit`.
- Policy lives in `policy/policy.hujson` and is the single source of truth.
- Device names should follow `role-location-number` so diagrams stay readable. Stale devices get removed from the admin console.
