# 02. Tags and ACLs

**Status: in progress** (policy written; tick the test matrix below once verified from each device)

## The problem

The default policy lets every device reach every port on every other device. A lost phone or a compromised VM could reach everything, including the Proxmox API and SSH.

## Design

Four tags by role. Rules are written between tags, never between individual IPs.

| Source | Destination | Ports | Why |
|---|---|---|---|
| `tag:pc` | `tag:server` | 22, 443, 8006, 5678 | Admin workstation needs SSH and web UIs |
| `tag:phone` | `tag:server` | 443, 8006 | Web UIs only. No SSH and no n8n editor from a device that can be lost |
| `tag:server` | `tag:server` | 8006 | n8n has to reach the Proxmox API (port 8006) |
| `tag:pc`, `tag:phone` | `autogroup:internet` | all | Allows use of an exit node |

Anything not listed is denied. That is the whole point.

## Applying it

1. Save the old policy as `policy/before-allow-all.hujson`.
2. Tag devices: admin console, machine menu, **Edit ACL tags**.
3. Paste `policy/policy.hujson` into **Access controls**.
4. The `tests` block runs on save. If a test fails, the save is rejected.

If something locks you out, the policy editor keeps version history and you can restore the previous version.

## Test matrix

Run these from each device and tick them off. Use `scripts/test-access.sh <host> <port>...` where a shell is available.

| From | To | Expected | Result |
|---|---|---|---|
| PC | server :22 | allowed | [ ] |
| PC | server :8006 | allowed | [ ] |
| Phone | server :8006 | allowed | [ ] |
| Phone | server :22 | blocked | [ ] |
| Server | PC :3389 | blocked | [ ] |
| Server | phone any | blocked | [ ] |
| PC | exit node routing | works | [ ] |

## Screenshots to add (blurred)

- [ ] `docs/images/acl-before.png`: allow-all policy
- [ ] `docs/images/acl-after.png`: policy with tests passing
- [ ] `docs/images/phone-ssh-blocked.png`: timeout from a phone
- [ ] `docs/images/machines-tagged.png`: machines list with tags

## Trade-offs of tagging everything

- Tagged devices are owned by the tag, not by me, and **key expiry is disabled** by default for them. Convenient for servers, a risk for a lost phone. Consider leaving phones untagged and writing rules for `autogroup:member` instead.
- Taildrop does not work between tagged devices.
- Any change to who can apply tags is a change to who can grant access, so `tagOwners` matters as much as the ACLs.
