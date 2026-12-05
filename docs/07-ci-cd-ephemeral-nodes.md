# 07. CI/CD with ephemeral nodes

> Plan only. If you have already done this, replace the plan with what was actually done, what broke and how you verified it.

**Status: not yet documented**

## Goal

A GitHub Actions job joins the tailnet as a short-lived tagged node, deploys to the homelab, then disappears. No standing credentials and no open ports.

## Plan

1. Add `tag:ci` to `tagOwners` and write a narrow ACL: `tag:ci` may reach only the deploy target and port.
2. Create an OAuth client in the admin console limited to creating auth keys for `tag:ci`.
3. Store the client ID and secret as GitHub secrets.
4. Use Tailscale's official GitHub Action. Check its README for the current major version and input names before copying:

```yaml
- name: Connect to tailnet
  uses: tailscale/github-action@v3   # confirm the current version
  with:
    oauth-client-id: ${{ secrets.TS_OAUTH_CLIENT_ID }}
    oauth-secret:    ${{ secrets.TS_OAUTH_SECRET }}
    tags: tag:ci
```

## Things to document

- Why OAuth clients instead of long-lived auth keys.
- That the runner node is ephemeral and vanishes after the job.
- Blast radius if the GitHub secret leaks (it is limited by the tag and ACL).
