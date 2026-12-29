variable "cloudflare_zone_id" {
  type        = string
  description = "Domain ID registered in Cloudflare dashboard, receive as variable because major upgrades broke and this simplify use"
}

variable "default_ttl" {
  type        = string
  description = "TTL in seconds of the DNS records, 1 for automatic"
}

variable "domain" {
  type        = string
  description = "Zone domain hosted in Migadu, e.g. example.com"
}

variable "hosted_email_verify" {
  type        = string
  description = "Verification code from the Migadu dashboard, without the hosted-email-verify= prefix"
}
