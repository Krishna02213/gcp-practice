# Artifact Registry: private Docker image storage (like AWS ECR).
# GitHub Actions pushes images here; Cloud Run pulls from here.

resource "google_artifact_registry_repository" "app" {
  repository_id = var.name
  location      = var.region
  format        = "DOCKER"
  description   = "Docker images for the gcp-practice app"

  depends_on = [google_project_service.apis]
}
