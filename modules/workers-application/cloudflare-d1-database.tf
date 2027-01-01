resource "cloudflare_d1_database" "main" {
  count      = var.d1_database ? 1 : 0
  account_id = var.cloudflare_account_id
  name       = "${var.name}-${random_uuid.d1[0].result}"

  # Turning d1_database off by mistake would delete the database and its data
  lifecycle {
    prevent_destroy = true
  }
}
