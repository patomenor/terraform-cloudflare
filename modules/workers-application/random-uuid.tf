# UUID v4 kept in the state, so the database name is stable between applies
resource "random_uuid" "d1" {
  count = var.d1_database ? 1 : 0
}
