# pages-token

Creates an API token for deploying Cloudflare Pages from CI, usable only from a
list of IPs.

## Usage

This example allows only GitHub Actions runners, using the
[`integrations/github`](https://registry.terraform.io/providers/integrations/github/latest/docs)
provider to get their IPs:

```hcl
data "github_ip_ranges" "main" {}

module "pages_token" {
  source = "git::https://github.com/patomenor/terraform-cloudflare.git//modules/pages-token?ref=<commit-sha>"

  domain                = "example.com"
  cloudflare_account_id = var.cloudflare_account_id
  allowed_ip_range      = data.github_ip_ranges.main.actions
}
```

Full example: [`examples/pages-token`](../../examples/pages-token).

## Created token

The token is named `<domain>-gh-actions-deploy` and has these permissions on the
whole account, not only on the project of `domain`:

- Pages Read
- Pages Write

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| `domain` | Domain, used only in the token name | `string` | n/a | yes |
| `cloudflare_account_id` | Account ID | `string` | n/a | yes |
| `allowed_ip_range` | IPs/CIDRs allowed to use the token | `list(string)` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| `token` | Token value (sensitive) |

When re-exporting the token from the root module, mark the output as sensitive:

```hcl
output "token" {
  value     = module.pages_token.token
  sensitive = true
}
```

The token value is also stored in the state, so keep the state private.

## Permissions

The API token used by the provider needs:

- User > API Tokens > Edit

**API Tokens > Edit** is only available when creating the token from the
**Create Additional Tokens** template in the dashboard. See
[this Cloudflare Community thread](https://community.cloudflare.com/t/what-permission-do-i-need-to-be-able-to-read-permission-groups/442549).
