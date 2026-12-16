variable "cloudflare_account_id" {
  type        = string
  description = "Account ID registered in Cloudflare dashboard, receive as variable because major upgrades broke and this simplify use"
}

variable "cloudflare_worker_bindings" {
  type = list(object({
    name = string
    type = string
    text = optional(string)
    id   = optional(string)
  }))

  default = []
}

variable "cloudflare_worker_compatibility_date" {
  type    = string
  default = "2024-10-10"
}

variable "cloudflare_worker_compatibility_flags" {
  type    = list(string)
  default = []
}

# variable "cloudflare_worker_module" {
#   type    = bool
#   default = true
# }

variable "cloudflare_worker_script_content" {
  type    = string
  default = <<EOF
export default {
  async fetch(request) {
    const data = {
      hello: "world",
    };

    return Response.json(data);
  },
};
EOF
}

variable "cloudflare_zone_id" {
  type        = string
  description = "Domain ID registered in Cloudflare dashboard, receive as variable because major upgrades broke and this simplify use"
}

variable "domain" {
  type        = string
  description = "Default domain to use in another workspaces"
}

variable "environment" {
  type        = string
  description = "production"
}

variable "fqdn" {
  type        = string
  description = "full name domain"
}

variable "name" {
  type = string
}

variable "d1_database" {
  type        = bool
  default     = false
  description = "Create a D1 database (named after the Worker) and bind it to the Worker"
}

variable "d1_binding_name" {
  type        = string
  default     = "DB"
  description = "Binding name used to expose the D1 database to the Worker (env.DB by default)"
}
