# Service account = the identity Cloud Run runs as.
# We give it only the permissions it needs (least privilege).

# Create the account
resource "google_service_account" "cloudrun" {
  account_id   = "${var.name}-run"            # Becomes the first part of the account's email
  display_name = "Cloud Run runtime identity" # Name shown in the console
}

# Read the DB password from Secret Manager.
# An IAM rule attached to one secret
resource "google_secret_manager_secret_iam_member" "cloudrun_db_password" {
  secret_id = google_secret_manager_secret.db_password.id # Which secret the rule is for
  role      = "roles/secretmanager.secretAccessor"        # Permission to read the secret's value
  # Who gets it: the Cloud Run account
  member = "serviceAccount:${google_service_account.cloudrun.email}"
}

# Read/write files in the app bucket (this bucket only).
# An IAM rule attached to one bucket
resource "google_storage_bucket_iam_member" "cloudrun_bucket" {
  bucket = google_storage_bucket.app_files.name # Which bucket the rule is for
  role   = "roles/storage.objectAdmin"          # Permission to create, read and delete files
  # Who gets it: the Cloud Run account
  member = "serviceAccount:${google_service_account.cloudrun.email}"
}
