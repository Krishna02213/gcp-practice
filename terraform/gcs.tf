# Cloud Storage bucket: where the app uploads files.

resource "google_storage_bucket" "app_files" {
  name     = "${var.project_id}-app-files" # must be globally unique
  location = var.region

  uniform_bucket_level_access = true       # permissions via IAM only
  public_access_prevention    = "enforced" # never allow public access

  force_destroy = true # lets `terraform destroy` delete it even if it has files
}
