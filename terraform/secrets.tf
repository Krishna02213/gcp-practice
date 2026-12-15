# Secret Manager: stores the DB password so it's never written in code.
# Cloud Run will read it at startup.

# The secret: a named container, with no value yet
resource "google_secret_manager_secret" "db_password" {
  secret_id = "${var.name}-db-password" # Name of the secret

  # Where copies of the secret are kept
  replication {
    auto {} # Let Google choose the locations
  }

  depends_on = [google_project_service.apis] # Wait until the APIs are enabled
}

# The secret's value (each new value is a new version)
resource "google_secret_manager_secret_version" "db_password" {
  secret      = google_secret_manager_secret.db_password.id # Which secret this value belongs to
  secret_data = random_password.db.result                   # The random password from sql.tf
}
