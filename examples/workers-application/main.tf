# Worker served at api.example.com, with secret bindings
module "worker" {
  source = "../../modules/workers-application"

  name                  = "api-example-com"
  environment           = "production"
  domain                = var.domain
  fqdn                  = "api.${var.domain}"
  cloudflare_account_id = var.cloudflare_account_id
  cloudflare_zone_id    = var.cloudflare_zone_id

  cloudflare_worker_bindings = [
    {
      name = "API_KEY"
      type = "secret_text"
      text = var.api_key
    },
    {
      name = "ENVIRONMENT"
      type = "plain_text"
      text = "production"
    },
  ]
}

output "script_name" {
  value = module.worker.script_name
}
