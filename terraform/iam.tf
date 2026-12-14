# Service account = the identity Cloud Run runs as.
# We give it only the permissions it needs (least privilege).

resource "google_service_account" "cloudrun" {
  account_id   = "${var.name}-run"
  display_name = "Cloud Run runtime identity"
}

# Read the DB password from Secret Manager.
resource "google_secret_manager_secret_iam_member" "cloudrun_db_password" {
  secret_id = google_secret_manager_secret.db_password.id
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${google_service_account.cloudrun.email}"
}

# Read/write files in the app bucket (this bucket only).
resource "google_storage_bucket_iam_member" "cloudrun_bucket" {
  bucket = google_storage_bucket.app_files.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.cloudrun.email}"
}
