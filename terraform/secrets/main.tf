# Secret Manager: stores the DB password so it's never written in code.
# Cloud Run will read it at startup.
# Apply first: apis/.

# Random strong password for the app user.
resource "random_password" "db" {
  length  = 24    # 24 characters long
  special = false # Letters and numbers only (avoids escaping problems)
}

# The secret: a named container, with no value yet
resource "google_secret_manager_secret" "db_password" {
  secret_id = "${var.name}-db-password" # Name of the secret

  # Where copies of the secret are kept
  replication {
    auto {} # Let Google choose the locations
  }
}

# The secret's value (each new value is a new version)
resource "google_secret_manager_secret_version" "db_password" {
  secret      = google_secret_manager_secret.db_password.id # Which secret this value belongs to
  secret_data = random_password.db.result                   # The random password generated above
}
