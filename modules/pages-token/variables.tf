variable "allowed_ip_range" {
  type        = list(string)
  description = "Deployment ips allowed to deploy pages"
}

variable "cloudflare_account_id" {
  type        = string
  description = "Account ID registered in Cloudflare dashboard, the token is limited to it"
}

variable "domain" {
  type        = string
  description = "Domain, used only in the token name"
}
