# Redirects www.example.com to example.com, plus an extra custom rule
module "www_redirect" {
  source = "../../modules/www-redirect-to-root"

  domain                = var.domain
  cloudflare_account_id = var.cloudflare_account_id
  cloudflare_zone_id    = var.cloudflare_zone_id

  rules = [
    {
      action = "redirect"
      action_parameters = {
        from_value = {
          status_code = 301
          target_url = {
            value = "https://${var.domain}/"
          }
          preserve_query_string = false
        }
      }
      expression  = "(http.request.uri.path eq \"/old\")"
      description = "Redirect /old to home"
      enabled     = true
    },
  ]
}
