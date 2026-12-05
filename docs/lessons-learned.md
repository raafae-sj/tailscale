# Lessons learned

## Tagged devices are not members

My first draft of the ACLs used `autogroup:member` as the source. After tagging the devices, that rule matched nothing, because a tagged device is owned by its tag and not by a user. Rules for tagged devices must use tags as sources. The `tests` block is what catches this, which is a good argument for always writing tests.

## Tagging changes more than access

Tagging a device disables key expiry for it, breaks Taildrop between tagged devices, and removes the default Funnel permission. Each of these is easy to miss and worth a line in the write-up.

## Allow-all is a decision, not a default to forget

The default policy is permissive on purpose, to get new users working. Leaving it in place on a tailnet that includes servers and phones means nothing limits the damage of a lost device.

## Check what is public

The Funnel badge in the machines list is easy to overlook. Audit with `tailscale funnel status` instead of assuming.

## Add your own below

- _What broke and how it was fixed._

## Funnel was exposing all of n8n

Auditing with `tailscale funnel status` showed Funnel serving `/` from the n8n port, which meant the whole app was public, not just a webhook. The badge in the console is easy to overlook. The fix is to expose only the path that needs to be public, or use Serve if nothing external needs to call in. See [04](04-serve-vs-funnel.md).
