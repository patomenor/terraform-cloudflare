# API token to deploy Pages, usable only from GitHub Actions runners
data "github_ip_ranges" "main" {}

module "pages_token" {
  source = "../../modules/pages-token"

  domain                = var.domain
  cloudflare_account_id = var.cloudflare_account_id
  allowed_ip_range      = data.github_ip_ranges.main.actions
}

output "token" {
  value     = module.pages_token.token
  sensitive = true
}
