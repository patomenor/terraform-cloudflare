output "script_name" {
  description = "Name of the Worker script"
  value       = cloudflare_workers_script.main.script_name
}

output "d1_database_id" {
  description = "ID of the D1 database (null when d1_database is false)"
  value       = try(cloudflare_d1_database.main[0].id, null)
}

output "d1_database_name" {
  description = "Name of the D1 database (null when d1_database is false)"
  value       = try(cloudflare_d1_database.main[0].name, null)
}
