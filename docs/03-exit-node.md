# 03. Exit node

**Status: in progress**

## Current state

The Proxmox host advertises itself as an exit node, and `vm-101` carries `tag:exit`. Traffic from a phone or PC can leave via home, which is useful on untrusted Wi-Fi or abroad.

## Open decision

Which node is the real exit node?

- **On the hypervisor:** simplest, but a networking mistake can affect everything running on the host.
- **On a VM or LXC:** isolated from the host. Better practice. Needs `/dev/net/tun` passed through for an LXC (see [05](05-subnet-router.md)).

Decision: _to fill in._

## Setup (on the node)

```bash
# Allow forwarding
echo 'net.ipv4.ip_forward = 1'          | sudo tee /etc/sysctl.d/99-tailscale.conf
echo 'net.ipv6.conf.all.forwarding = 1' | sudo tee -a /etc/sysctl.d/99-tailscale.conf
sudo sysctl -p /etc/sysctl.d/99-tailscale.conf

# Advertise
sudo tailscale up --advertise-exit-node
```

Then approve it in the admin console: machine menu, **Edit route settings**, **Use as exit node**.

## Using it

On a client: choose the exit node in the Tailscale app, or `tailscale set --exit-node=<name>`.

Your ACL must allow `autogroup:internet` for the client. See [02](02-tags-and-acls.md).

## Verify

- [ ] Public IP changes to the home connection when the exit node is on.
- [ ] DNS does not leak (check with a DNS leak test).
- [ ] Latency measured from a remote location: _add numbers here_.
- [ ] Behaviour when the exit node is down: _document it._
