variable "allowed_ip_range" {
  type        = list(string)
  description = "Deployment ips allowed to deploy"
}

variable "cloudflare_account_id" {
  type        = string
  description = "Account ID registered in Cloudflare dashboard, receive as variable because major upgrades broke and this simplify use"
}

variable "domain" {
  type        = string
  description = "Domain, used only in the token name"
}
