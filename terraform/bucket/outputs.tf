# Values printed after apply, which other folders can read from this state.

# Name of the file bucket (used by iam/ and cloudrun/)
output "bucket_name" {
  value = google_storage_bucket.app_files.name
}
