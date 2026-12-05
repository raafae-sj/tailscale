# 05. Subnet router

> Plan only. If you have already done this, replace the plan with what was actually done, what broke and how you verified it.

**Status: not yet documented**

## Goal

Reach the Proxmox web UI at its normal name when I am away from home, without installing Tailscale on every LAN device.

## Observation

The `pve` hostname resolves (in public DNS) to a **private LAN address**, so it only works at home. If a subnet router advertises that LAN subnet, the private address becomes reachable over the tailnet and the same hostname and Let's Encrypt certificate may just work, with no split DNS. Split DNS is only needed if name resolution itself fails. Verify this rather than assume.

## Plan

1. Create a small LXC (low RAM; the host only has 8 GB).
2. Pass `/dev/net/tun` through. In `/etc/pve/lxc/<id>.conf` on the host:

   ```
   lxc.cgroup2.devices.allow: c 10:200 rwm
   lxc.mount.entry: /dev/net/tun dev/net/tun none bind,create=file
   ```
3. Inside the LXC, enable forwarding and advertise the LAN:

   ```bash
   echo 'net.ipv4.ip_forward = 1' | sudo tee /etc/sysctl.d/99-tailscale.conf
   sudo sysctl -p /etc/sysctl.d/99-tailscale.conf
   sudo tailscale up --advertise-routes=192.168.X.0/24   # your LAN
   ```
4. Approve the route in the admin console.
5. Add an ACL rule allowing the right tags to reach the subnet.
6. Test from a phone on mobile data.

## Things to document

- What happens if the router LXC is down.
- Conflicts if a remote network uses the same subnet.
- Why a subnet router and not Tailscale on every device.
- Whether split DNS was needed.
