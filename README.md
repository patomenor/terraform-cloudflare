# terraform-cloudflare

OpenTofu/Terraform modules for Cloudflare Workers, Pages, API tokens,
email records and redirects.

## Modules

| Module | Description | Examples |
| ------ | ----------- | -------- |
| [`workers-application`](modules/workers-application) | Worker script, route, custom domain, bindings and optional D1 database | [basic](examples/workers-application), [with D1](examples/workers-application-d1) |
| [`pages-project`](modules/pages-project) | Pages project with custom domain and DNS record | [basic](examples/pages-project) |
| [`workers-token`](modules/workers-token) | API token to deploy Workers, limited to a list of IPs | [GitHub Actions](examples/workers-token) |
| [`pages-token`](modules/pages-token) | API token to deploy Pages, limited to a list of IPs | [GitHub Actions](examples/pages-token) |
| [`mailgun-records`](modules/mailgun-records) | Mailgun domain, SMTP credential and their DNS records | n/a |
| [`migadu-records`](modules/migadu-records) | DNS records to host a domain's email in Migadu | n/a |
| [`www-redirect-to-root`](modules/www-redirect-to-root) | Redirects `www.<domain>` to `<domain>`, with optional extra rules | [with an extra rule](examples/www-redirect-to-root) |

Each module's README lists its inputs, outputs and the permissions it needs.

## Requirements

| Name | Version |
| ---- | ------- |
| OpenTofu or Terraform | `~> 1.11.1` |
| [`cloudflare/cloudflare`](https://registry.terraform.io/providers/cloudflare/cloudflare/5.15.0/docs) | `5.15.0` |
| [`wgebis/mailgun`](https://registry.terraform.io/providers/wgebis/mailgun/0.7.7/docs) | `0.7.7`, only for `mailgun-records` |
| [`hashicorp/random`](https://registry.terraform.io/providers/hashicorp/random/latest/docs) | `~> 3.0`, only for `mailgun-records` |

## Usage

Configure the provider and reference a module straight from Git:

```hcl
terraform {
  required_version = "~> 1.11.1"
  required_providers {
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "5.15.0"
    }
  }
}

provider "cloudflare" {}

module "pages" {
  source = "git::https://github.com/patomenor/terraform-cloudflare.git//modules/pages-project?ref=<commit-sha>"

  name                  = "example-com"
  domain                = "example.com"
  cloudflare_account_id = var.cloudflare_account_id
  cloudflare_zone_id    = var.cloudflare_zone_id
}
```

Replace `<commit-sha>` with the commit you want to use. Without `?ref=`, the
module follows `main` and can change on the next `init -upgrade`.

The provider reads its credentials from the environment:

```sh
export CLOUDFLARE_API_TOKEN="..."
```

The account and zone IDs are on the zone's overview page in the Cloudflare
dashboard.

## Validating the examples

The [`examples/`](examples) use relative paths, so they check the local version
of the modules. No credentials are needed:

```sh
cd examples/workers-application-d1
tofu init -backend=false
tofu validate
```

## License

[MIT](LICENSE)
