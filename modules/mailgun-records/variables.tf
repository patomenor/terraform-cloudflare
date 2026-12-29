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
  description = "Zone domain, e.g. example.com"
}

variable "mailgun_dmarc" {
  type        = string
  description = "Full content of the DMARC TXT record, e.g. v=DMARC1; p=none;"
}

variable "mailgun_dkim_key_size" {
  type        = number
  description = "DKIM key size in bits, e.g. 1024 or 2048"
  default     = 2048
}

variable "mailgun_region" {
  type        = string
  description = "Mailgun region where the domain is created, us or eu"
  default     = "eu"
}

variable "mailgun_smtp_host" {
  type        = string
  description = "SMTP host, only returned in the host output"
  default     = "smtp.mailgun.org"
}

variable "mailgun_smtp_port" {
  type        = number
  description = "SMTP port, only returned in the port output"
  default     = 587
}

variable "mailgun_spam_action" {
  type        = string
  description = "Mailgun spam filter action for received messages: disabled or tag"
  default     = "disabled"
}

variable "mailgun_username" {
  type        = string
  description = "Local part of the SMTP credential, the part before @"
  default     = "no-reply"
}

variable "subdomain" {
  type        = string
  description = "Subdomain used to send emails, joined with domain to name the Mailgun domain"
}
