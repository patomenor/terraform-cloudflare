# workers-application

Creates a Worker served on `fqdn`, with optional bindings and D1 database.

The module only manages the Worker's infrastructure. The code is expected to be
deployed by CI: changes to the script content are ignored after creation.

## Usage

```hcl
module "worker" {
  source = "git::https://github.com/patomenor/terraform-cloudflare.git//modules/workers-application?ref=<commit-sha>"

  name                  = "api-example-com"
  environment           = "production"
  domain                = "example.com"
  fqdn                  = "api.example.com"
  cloudflare_account_id = var.cloudflare_account_id
  cloudflare_zone_id    = var.cloudflare_zone_id
}
```

Full examples: [basic](../../examples/workers-application) and
[with D1](../../examples/workers-application-d1).

## Resources

| Resource | Purpose |
| -------- | ------- |
| `cloudflare_workers_script` | The Worker, with `index.js` as main module |
| `cloudflare_workers_custom_domain` | Serves the Worker on `fqdn` |
| `cloudflare_workers_route` | Routes `<fqdn>/*` to the Worker |
| `cloudflare_d1_database` | Only when `d1_database = true` |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| `name` | Worker script name, also used as the D1 database name | `string` | n/a | yes |
| `environment` | Worker environment, e.g. `production` | `string` | n/a | yes |
| `domain` | Zone domain. Currently not used by any resource | `string` | n/a | yes |
| `fqdn` | Full hostname that serves the Worker | `string` | n/a | yes |
| `cloudflare_account_id` | Account ID | `string` | n/a | yes |
| `cloudflare_zone_id` | Zone ID | `string` | n/a | yes |
| `cloudflare_worker_bindings` | Worker [bindings](#bindings) | `list(object)` | `[]` | no |
| `cloudflare_worker_compatibility_date` | [Compatibility date](https://developers.cloudflare.com/workers/configuration/compatibility-dates/) | `string` | `"2024-10-10"` | no |
| `cloudflare_worker_compatibility_flags` | Compatibility flags | `list(string)` | `[]` | no |
| `cloudflare_worker_script_content` | Initial script content, ignored after creation | `string` | "hello world" JSON response | no |
| `d1_database` | Create a [D1 database](#d1-database) and bind it to the Worker | `bool` | `false` | no |
| `d1_binding_name` | Binding name of the D1 database | `string` | `"DB"` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| `script_name` | Worker script name |
| `d1_database_id` | D1 database ID (`null` when `d1_database = false`) |
| `d1_database_name` | D1 database name (`null` when `d1_database = false`) |

## Bindings

Each binding has a `name`, a `type` and either `text` (for text values) or `id`
(for other resources):

```hcl
cloudflare_worker_bindings = [
  { name = "API_KEY", type = "secret_text", text = var.api_key },
  { name = "MODE", type = "plain_text", text = "production" },
  { name = "OTHER_DB", type = "d1", id = cloudflare_d1_database.other.id },
]
```

Only these four attributes are supported, so binding types that need others
(such as `bucket_name` or `namespace_id`) can't be configured here.

## D1 database

With `d1_database = true`, the module creates a database named after the Worker
and binds it as `env.DB` (change the name with `d1_binding_name`):

```js
export default {
  async fetch(request, env) {
    const { results } = await env.DB.prepare("SELECT 1 AS ok").all();
    return Response.json(results);
  },
};
```

### Migrations

The module does not manage the schema. Apply migrations with
[Wrangler](https://developers.cloudflare.com/d1/reference/migrations/), using
the `d1_database_name` output:

```sh
wrangler d1 migrations apply <d1_database_name> --remote
```

The token created by [`workers-token`](../workers-token) has no D1 permission,
so migrations need a token with **Account > D1 > Edit**.

### Removing the database

The database has `prevent_destroy`: setting `d1_database` back to `false` makes
the plan fail instead of deleting the data.

To stop managing the database but keep it in Cloudflare, remove it from the
state before setting `d1_database = false` (adjust `module.worker` to your
module's name):

```sh
tofu state rm 'module.worker.cloudflare_d1_database.main[0]'
```

If you also want to delete the data, delete the database in Cloudflare
afterwards.

## Permissions

The API token used by the provider needs:

- Account > Workers Scripts > Edit
- Zone > Workers Routes > Edit
- Account > D1 > Edit (only with `d1_database = true`)
