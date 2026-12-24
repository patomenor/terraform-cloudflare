# workers-token

Creates an API token for deploying Cloudflare Workers from CI, usable only from
a list of IPs.

## Usage

This example allows only GitHub Actions runners, using the
[`integrations/github`](https://registry.terraform.io/providers/integrations/github/latest/docs)
provider to get their IPs:

```hcl
data "github_ip_ranges" "main" {}

module "workers_token" {
  source = "git::https://github.com/patomenor/terraform-cloudflare.git//modules/workers-token?ref=<commit-sha>"

  domain                = "example.com"
  cloudflare_account_id = var.cloudflare_account_id
  cloudflare_zone_id    = var.cloudflare_zone_id
  allowed_ip_range      = data.github_ip_ranges.main.actions
}
```

Full example: [`examples/workers-token`](../../examples/workers-token).

## Created token

The token is named `<domain>-gh-actions-deploy` and has these permissions, all
scoped to the account rather than to a single zone or Worker:

- Workers Scripts Read and Write
- Workers Routes Read and Write
- Memberships Read
- User Details Read

It has no D1 permission, so it can't apply D1 migrations.

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| `domain` | Domain, used only in the token name | `string` | n/a | yes |
| `cloudflare_account_id` | Account ID | `string` | n/a | yes |
| `cloudflare_zone_id` | Zone ID. Currently not used by any resource | `string` | n/a | yes |
| `allowed_ip_range` | IPs/CIDRs allowed to use the token | `list(string)` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| `token` | Token value (sensitive) |

When re-exporting the token from the root module, mark the output as sensitive:

```hcl
output "token" {
  value     = module.workers_token.token
  sensitive = true
}
```

The token value is also stored in the state, so keep the state private.

## Permissions

The API token used by the provider needs:

- User > API Tokens > Edit
- User > Memberships > Read
- User > User Details > Read

**API Tokens > Edit** is only available when creating the token from the
**Create Additional Tokens** template in the dashboard. See
[this Cloudflare Community thread](https://community.cloudflare.com/t/what-permission-do-i-need-to-be-able-to-read-permission-groups/442549).
