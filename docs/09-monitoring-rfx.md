# 09. Monitoring through R.F.X.

> Plan only. If you have already done this, replace the plan with what was actually done, what broke and how you verified it.

**Status: not yet documented**

## Goal

R.F.X. (n8n + Telegram) alerts me when a tailnet device goes offline or a key is about to expire.

## Plan

1. In n8n, an HTTP Request node calls the Tailscale API:

   ```
   GET https://api.tailscale.com/api/v2/tailnet/-/devices
   ```
   Authenticate with an OAuth token or API key stored in n8n credentials (not in the workflow JSON).
2. A Code node (JavaScript) filters devices by `lastSeen` and key expiry. Verify the field names against a real response before relying on them.
3. A Telegram node sends the alert.
4. Run on a schedule (for example every 10 minutes).

```javascript
// Sketch only: confirm field names against the real API response
const now = Date.now();
const staleMs = 15 * 60 * 1000;
return $input.first().json.devices
  .filter(d => now - new Date(d.lastSeen).getTime() > staleMs)
  .map(d => ({ json: { name: d.name, lastSeen: d.lastSeen } }));
```

## Principles (same as the rest of R.F.X.)

- Read-only access first. The token must not be able to change the tailnet.
- `Continue on Fail` on HTTP nodes so one failure does not stop the workflow.
- No credentials in exported workflow JSON before it goes in a repo.
