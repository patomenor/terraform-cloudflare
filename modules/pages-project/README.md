# pages-project

Creates a Cloudflare Pages project with a custom domain and its DNS record.

## Usage

```hcl
module "pages" {
  source = "git::https://github.com/patomenor/terraform-cloudflare.git//modules/pages-project?ref=<commit-sha>"

  name                  = "blog-example-com"
  domain                = "example.com"
  subdomain             = "blog"
  cloudflare_account_id = var.cloudflare_account_id
  cloudflare_zone_id    = var.cloudflare_zone_id
}
```

This serves the project on `blog.example.com`. Omit `subdomain` to use the apex
domain (`example.com`).

Full example: [`examples/pages-project`](../../examples/pages-project).

## Resources

| Resource | Purpose |
| -------- | ------- |
| `cloudflare_pages_project` | The Pages project |
| `cloudflare_pages_domain` | Custom domain of the project |
| `cloudflare_dns_record` | Proxied `CNAME` to the project's `pages.dev` hostname |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| `name` | Pages project name | `string` | n/a | yes |
| `domain` | Zone domain | `string` | n/a | yes |
| `subdomain` | Subdomain that serves the project, `@` for the apex | `string` | `"@"` | no |
| `cloudflare_account_id` | Account ID | `string` | n/a | yes |
| `cloudflare_zone_id` | Zone ID | `string` | n/a | yes |
| `cloudflare_production_branch` | Production branch | `string` | `"main"` | no |
| `cloudflare_production_config` | Production [environment configuration](#environment-configuration) | `object` | no variables | no |
| `cloudflare_preview_config` | Preview [environment configuration](#environment-configuration) | `object` | no variables | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| `project_name` | Pages project name |

## Environment configuration

Production and preview are configured separately, with the same format. When you
set one of them, both `env_vars` and `fail_open` are required:

```hcl
cloudflare_production_config = {
  fail_open = false
  env_vars = {
    NODE_VERSION = { type = "plain_text", value = "22" }
    API_KEY      = { type = "secret_text", value = var.api_key }
  }
}
```

Other deployment settings, such as the compatibility date and flags, are ignored
by the module, so changes made outside it are kept.

## Permissions

The API token used by the provider needs:

- Account > Cloudflare Pages > Edit
- Zone > DNS > Edit
