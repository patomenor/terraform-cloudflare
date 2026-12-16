# Worker with its own D1 database, available in the code as env.DB
module "worker" {
  source = "../../modules/workers-application"

  name                  = "app-example-com"
  environment           = "production"
  domain                = var.domain
  fqdn                  = "app.${var.domain}"
  cloudflare_account_id = var.cloudflare_account_id
  cloudflare_zone_id    = var.cloudflare_zone_id

  d1_database = true
  # d1_binding_name = "DB" # default
}

# Use with: wrangler d1 migrations apply <name> --remote
output "d1_database_name" {
  value = module.worker.d1_database_name
}

output "d1_database_id" {
  value = module.worker.d1_database_id
}
