variable "domain" {
  type        = string
  description = "Zone domain that receives the redirects from www, e.g. example.com"
}

variable "cloudflare_zone_id" {
  type        = string
  description = "Domain ID registered in Cloudflare dashboard"
}

variable "rules" {
  description = "Additional list of rules to add to the ruleset"
  type        = any
  default     = []
}

variable "ruleset" {
  description = "Alias for var.rules: additional list of rules to add to the ruleset"
  type        = any
  default     = []
}
