locals {
  d1_bindings = [
    for db in cloudflare_d1_database.main : {
      name = var.d1_binding_name
      type = "d1"
      id   = db.id
    }
  ]

  bindings = concat(var.cloudflare_worker_bindings, local.d1_bindings)
}
