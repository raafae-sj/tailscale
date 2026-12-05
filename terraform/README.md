# Terraform starter (untested)

Manages the tailnet ACL from `policy/policy.hujson`.

```bash
export TAILSCALE_OAUTH_CLIENT_ID=...      # never put these in files
export TAILSCALE_OAUTH_CLIENT_SECRET=...
terraform init
terraform plan
```

Read the plan carefully before applying. A bad ACL can lock you out of your own devices. Pin the provider version after `terraform init` and check the provider docs for current argument names.
