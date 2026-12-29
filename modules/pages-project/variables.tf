variable "cloudflare_account_id" {
  type        = string
  description = "Account ID registered in Cloudflare dashboard"
}

variable "cloudflare_preview_config" {
  description = "Preview environment configuration"
  type = object({
    env_vars = map(object({
      type  = string
      value = string
    }))
    fail_open = bool
  })
  default = {
    env_vars  = {}
    fail_open = false
  }
}

variable "cloudflare_production_config" {
  description = "Production environment configuration"
  type = object({
    env_vars = map(object({
      type  = string
      value = string
    }))
    fail_open = bool
  })
  default = {
    env_vars  = {}
    fail_open = false
  }
}

variable "cloudflare_production_branch" {
  type        = string
  description = "Git branch used for production deployments"
  default     = "main"
}

variable "cloudflare_zone_id" {
  type        = string
  description = "Domain ID registered in Cloudflare dashboard, receive as variable because major upgrades broke and this simplify use"
}

variable "domain" {
  type        = string
  description = "Zone domain, e.g. example.com"
}

variable "name" {
  type        = string
  description = "Pages project name"
}

variable "subdomain" {
  type        = string
  description = "Subdomain that serves the project, @ for the apex"
  default     = "@"
}
