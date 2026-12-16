# terraform-cloudflare

OpenTofu/Terraform modules for Cloudflare (provider `cloudflare/cloudflare`
`5.15.0`, OpenTofu `~> 1.11.1`).

Use a module straight from Git:

```hcl
module "worker" {
  source = "git::https://github.com/patomenor/terraform-cloudflare.git//modules/workers-application"
  # ...
}
```

Pin a commit or tag with `?ref=<sha>` at the end of the `source` to avoid
picking up changes from `main`.

Usage examples for every module live in [`examples/`](examples); they use
relative paths (`../../modules/...`) so they can be validated locally:

```sh
cd examples/workers-application-d1
tofu init -backend=false
tofu validate
```

## Modules

| Module | Description | Example |
| ------ | ----------- | ------- |
| [`workers-application`](modules/workers-application) | Worker script, route, custom domain, bindings and optional D1 database | [`workers-application`](examples/workers-application), [`workers-application-d1`](examples/workers-application-d1) |
| [`pages-project`](modules/pages-project) | Pages project with custom domain and DNS record | [`pages-project`](examples/pages-project) |
| [`pages-token`](modules/pages-token) | API token to deploy Pages, limited to a list of IPs | [`pages-token`](examples/pages-token) |
| [`workers-token`](modules/workers-token) | API token to deploy Workers (scripts and routes), limited to a list of IPs | [`workers-token`](examples/workers-token) |
| [`www-redirect-to-root`](modules/www-redirect-to-root) | Redirects `www.<domain>` to `<domain>`, with extra ruleset rules | [`www-redirect-to-root`](examples/www-redirect-to-root) |

### workers-application

Creates a Worker (`cloudflare_workers_script`) served on `fqdn` through a
custom domain and a route (`<fqdn>/*`). The script content is managed by CI:
changes to `content` are ignored after creation.

| Variable | Type | Default | Description |
| -------- | ---- | ------- | ----------- |
| `name` | `string` | | Worker script name (also used as the D1 database name) |
| `environment` | `string` | | Worker environment, e.g. `production` |
| `domain` | `string` | | Zone domain |
| `fqdn` | `string` | | Hostname that serves the Worker |
| `cloudflare_account_id` | `string` | | Account ID |
| `cloudflare_zone_id` | `string` | | Zone ID |
| `cloudflare_worker_bindings` | `list(object)` | `[]` | Bindings: `{ name, type, text = optional, id = optional }` |
| `cloudflare_worker_compatibility_date` | `string` | `2024-10-10` | Compatibility date |
| `cloudflare_worker_compatibility_flags` | `list(string)` | `[]` | Compatibility flags |
| `cloudflare_worker_script_content` | `string` | hello world | Initial script content |
| `d1_database` | `bool` | `false` | Create a D1 database and bind it to the Worker |
| `d1_binding_name` | `string` | `DB` | Binding name of the D1 database (`env.DB`) |

| Output | Description |
| ------ | ----------- |
| `script_name` | Worker script name |
| `d1_database_id` | D1 database ID (`null` when `d1_database = false`) |
| `d1_database_name` | D1 database name (`null` when `d1_database = false`) |

#### Bindings

Text bindings use `text`; bindings to other resources use `id`:

```hcl
cloudflare_worker_bindings = [
  { name = "API_KEY", type = "secret_text", text = var.api_key },
  { name = "MODE", type = "plain_text", text = "production" },
  { name = "OTHER_DB", type = "d1", id = cloudflare_d1_database.other.id },
]
```

#### D1

With `d1_database = true` the module creates a `cloudflare_d1_database` named
after the Worker (`name`) and adds a `d1` binding (`d1_binding_name`, `DB` by
default), so the Worker reads it as `env.DB`:

```hcl
module "worker" {
  source = "git::https://github.com/patomenor/terraform-cloudflare.git//modules/workers-application"
  # ...
  d1_database = true
}
```

```js
export default {
  async fetch(request, env) {
    const { results } = await env.DB.prepare("SELECT 1 AS ok").all();
    return Response.json(results);
  },
};
```

The database has `prevent_destroy`: setting `d1_database` back to `false` makes
the plan fail instead of deleting the data. To really remove it, delete the
`lifecycle` block or remove it from the state first.

Schema migrations are not managed by the module; apply them with
[Wrangler](https://developers.cloudflare.com/d1/reference/migrations/) using
the `d1_database_name` output:

```sh
wrangler d1 migrations apply <d1_database_name> --remote
```

### pages-project

Creates a Pages project, its custom domain and a proxied `CNAME` record.
`subdomain = "@"` (default) serves the project on the apex domain.

| Variable | Type | Default | Description |
| -------- | ---- | ------- | ----------- |
| `name` | `string` | | Pages project name |
| `domain` | `string` | | Zone domain |
| `subdomain` | `string` | `@` | Subdomain (`@` for the apex) |
| `cloudflare_account_id` | `string` | | Account ID |
| `cloudflare_zone_id` | `string` | | Zone ID |
| `cloudflare_production_branch` | `string` | `main` | Production branch |
| `cloudflare_production_config` | `object` | no env vars | `{ env_vars = map({ type, value }), fail_open }` |
| `cloudflare_preview_config` | `object` | no env vars | Same shape as the production config |

| Output | Description |
| ------ | ----------- |
| `project_name` | Pages project name |

### pages-token

API token named `<domain>-gh-actions-deploy` with `Pages Read` and
`Pages Write` on the account, usable only from `allowed_ip_range`.

| Variable | Type | Description |
| -------- | ---- | ----------- |
| `domain` | `string` | Domain, used in the token name |
| `cloudflare_account_id` | `string` | Account ID |
| `allowed_ip_range` | `list(string)` | IPs/CIDRs allowed to use the token (e.g. GitHub Actions) |

| Output | Description |
| ------ | ----------- |
| `token` | Token value |

### workers-token

API token named `<domain>-gh-actions-deploy` with Workers Scripts and Workers
Routes read/write, Memberships Read and User Details Read, usable only from
`allowed_ip_range`.

| Variable | Type | Description |
| -------- | ---- | ----------- |
| `domain` | `string` | Domain, used in the token name |
| `cloudflare_account_id` | `string` | Account ID |
| `cloudflare_zone_id` | `string` | Zone ID |
| `allowed_ip_range` | `list(string)` | IPs/CIDRs allowed to use the token (e.g. GitHub Actions) |

| Output | Description |
| ------ | ----------- |
| `token` | Token value (sensitive) |

### www-redirect-to-root

Creates proxied `www` `A`/`AAAA` records and a dynamic redirect ruleset that
sends `www.<domain>/<path>` to `https://<domain>/<path>` (302). Extra rules for
the same ruleset can be passed in `rules` (or its alias `ruleset`).

| Variable | Type | Default | Description |
| -------- | ---- | ------- | ----------- |
| `domain` | `string` | | Apex domain |
| `cloudflare_account_id` | `string` | | Account ID |
| `cloudflare_zone_id` | `string` | | Zone ID |
| `rules` | `any` | `[]` | Extra rules for the redirect ruleset |
| `ruleset` | `any` | `[]` | Alias for `rules` |
