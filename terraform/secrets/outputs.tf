# Values printed after apply, which other folders can read from this state.

# Name of the secret (used by iam/ and cloudrun/)
output "db_password_secret_id" {
  value = google_secret_manager_secret.db_password.secret_id
}

# The password itself (used by sql/ to set the DB user password)
output "db_password" {
  value     = random_password.db.result
  sensitive = true # Hide it in the terminal (it is still in the state file)
}
