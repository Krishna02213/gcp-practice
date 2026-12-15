# Values printed after apply, which other folders can read from this state.

# Private IP of the database (used by cloudrun/)
output "private_ip" {
  value = google_sql_database_instance.postgres.private_ip_address
}

# Name of the database (used by cloudrun/)
output "db_name" {
  value = google_sql_database.app.name
}

# Name of the database user (used by cloudrun/)
output "db_user" {
  value = google_sql_user.app.name
}
