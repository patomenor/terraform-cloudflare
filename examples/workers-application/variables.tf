variable "cloudflare_account_id" {
  type = string
}

variable "cloudflare_zone_id" {
  type = string
}

variable "domain" {
  type    = string
  default = "example.com"
}

variable "api_key" {
  type      = string
  sensitive = true
}
