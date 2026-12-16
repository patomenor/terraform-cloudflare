# API token to deploy Workers, usable only from GitHub Actions runners
data "github_ip_ranges" "main" {}

module "workers_token" {
  source = "../../modules/workers-token"

  domain                = var.domain
  cloudflare_account_id = var.cloudflare_account_id
  cloudflare_zone_id    = var.cloudflare_zone_id
  allowed_ip_range      = data.github_ip_ranges.main.actions
}

output "token" {
  value     = module.workers_token.token
  sensitive = true
}
