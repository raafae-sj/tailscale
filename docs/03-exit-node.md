# 03. Exit node

**Status: done** (enabled and visible in the admin console)

## Current state

The Proxmox host is enabled as an exit node (the Exit Node badge in the machines list). `vm-101` also carries the `tag:exit` tag. Traffic from a phone or PC can leave via home, useful on untrusted Wi-Fi or abroad.

## Design notes

- Running the exit node on the hypervisor is the simplest option, but a networking mistake there can affect everything the host runs. The cleaner design is a small VM or LXC dedicated to routing (see [05](05-subnet-router.md)).
- Clients need an ACL rule allowing `autogroup:internet`. See [02](02-tags-and-acls.md).

## Setup (on the node)

```bash
echo 'net.ipv4.ip_forward = 1'          | sudo tee /etc/sysctl.d/99-tailscale.conf
echo 'net.ipv6.conf.all.forwarding = 1' | sudo tee -a /etc/sysctl.d/99-tailscale.conf
sudo sysctl -p /etc/sysctl.d/99-tailscale.conf

sudo tailscale up --advertise-exit-node
```

Approve it in the admin console (machine menu, **Edit route settings**, **Use as exit node**).

## Using it

In the Tailscale app choose the exit node, or on a shell: `tailscale set --exit-node=<name>`.

## Checks worth recording

Add the results here when you run them: public IP before and after, a DNS leak test, latency from outside home, and what a phone does when the exit node is turned off.
