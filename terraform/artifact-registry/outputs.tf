# Values printed after apply, which other folders can read from this state.

# Name of the image repository (used by cloudrun/ and github-actions/)
output "repository_id" {
  value = google_artifact_registry_repository.app.repository_id
}

# Region of the repository (used by github-actions/)
output "location" {
  value = google_artifact_registry_repository.app.location
}

# Address to push Docker images to
output "image_repo" {
  value = "${var.region}-docker.pkg.dev/${var.project_id}/${google_artifact_registry_repository.app.repository_id}"
}
