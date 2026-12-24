# www-redirect-to-root

Redirects `www.<domain>` to `https://<domain>` with a 302, keeping the path and
query string:

```text
www.example.com/post?id=1  ->  https://example.com/post?id=1
```

## Usage

```hcl
module "www_redirect" {
  source = "git::https://github.com/patomenor/terraform-cloudflare.git//modules/www-redirect-to-root?ref=<commit-sha>"

  domain                = "example.com"
  cloudflare_account_id = var.cloudflare_account_id
  cloudflare_zone_id    = var.cloudflare_zone_id
}
```

Full example: [`examples/www-redirect-to-root`](../../examples/www-redirect-to-root).

## Resources

| Resource | Purpose |
| -------- | ------- |
| `cloudflare_dns_record` | Proxied `www` records, `A` (`192.0.2.1`) and `AAAA` (`100::`) |
| `cloudflare_ruleset` | Zone ruleset with the redirect and any extra rules |

The record addresses are placeholders: Cloudflare answers with the redirect
before reaching an origin.

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| `domain` | Apex domain | `string` | n/a | yes |
| `cloudflare_account_id` | Account ID. Currently not used by any resource | `string` | n/a | yes |
| `cloudflare_zone_id` | Zone ID | `string` | n/a | yes |
| `rules` | [Extra rules](#extra-rules) for the ruleset | `any` | `[]` | no |
| `ruleset` | Alias for `rules`. If both are set, both are added | `any` | `[]` | no |

This module has no outputs.

## Extra rules

A zone has a single ruleset for the `http_request_dynamic_redirect` phase, and
this module manages it. Add the zone's other redirects through `rules` instead
of creating another ruleset:

```hcl
rules = [
  {
    action = "redirect"
    action_parameters = {
      from_value = {
        status_code = 301
        target_url = {
          value = "https://example.com/"
        }
        preserve_query_string = false
      }
    }
    expression  = "(http.request.uri.path eq \"/old\")"
    description = "Redirect /old to home"
    enabled     = true
  },
]
```

Extra rules come after the `www` redirect, in the order `rules`, then `ruleset`.
They use the format of `rules` in
[`cloudflare_ruleset`](https://registry.terraform.io/providers/cloudflare/cloudflare/5.15.0/docs/resources/ruleset).

## Permissions

The API token used by the provider needs:

- Zone > Single Redirect > Edit
- Zone > DNS > Edit
