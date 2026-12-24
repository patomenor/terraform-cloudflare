# Pages project served at blog.example.com (use subdomain = "@" for the apex)
module "pages" {
  source = "../../modules/pages-project"

  name                  = "blog-example-com"
  domain                = var.domain
  subdomain             = "blog"
  cloudflare_account_id = var.cloudflare_account_id
  cloudflare_zone_id    = var.cloudflare_zone_id

  cloudflare_production_config = {
    fail_open = false
    env_vars = {
      NODE_VERSION = {
        type  = "plain_text"
        value = "22"
      }
    }
  }
}

output "project_name" {
  value = module.pages.project_name
}
