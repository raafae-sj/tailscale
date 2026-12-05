terraform {
  required_providers {
    tailscale = {
      source = "tailscale/tailscale"
      # Pin a version after the first `terraform init`.
    }
  }
}

# Credentials come from environment variables:
#   TAILSCALE_OAUTH_CLIENT_ID, TAILSCALE_OAUTH_CLIENT_SECRET
provider "tailscale" {}

resource "tailscale_acl" "policy" {
  acl = file("${path.module}/../policy/policy.hujson")
}
