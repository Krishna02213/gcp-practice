# Artifact Registry: private Docker image storage (like AWS ECR).
# GitHub Actions pushes images here; Cloud Run pulls from here.

# Create one image repository
resource "google_artifact_registry_repository" "app" {
  repository_id = var.name                                 # Repository name, e.g. gcp-practice
  location      = var.region                               # Keep images in the same region as Cloud Run
  format        = "DOCKER"                                 # This repo stores Docker images (not npm, Maven, etc.)
  description   = "Docker images for the gcp-practice app" # Text shown in the GCP console

  depends_on = [google_project_service.apis] # Wait until the APIs are enabled
}
