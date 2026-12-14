# Keyless login for GitHub Actions (Workload Identity Federation).
# GitHub gives each workflow run a short-lived signed token (OIDC).
# GCP trusts tokens from OUR repo only, and swaps them for temporary
# GCP credentials — so no JSON key is ever stored in GitHub.

# 1. Identity pool — a container for external identities.
resource "google_iam_workload_identity_pool" "github" {
  workload_identity_pool_id = "github-pool"
  display_name              = "GitHub Actions"

  depends_on = [google_project_service.apis]
}

# 2. Provider — trusts GitHub's token issuer, only for our repo.
resource "google_iam_workload_identity_pool_provider" "github" {
  workload_identity_pool_id          = google_iam_workload_identity_pool.github.workload_identity_pool_id
  workload_identity_pool_provider_id = "github-provider"
  display_name                       = "GitHub OIDC"

  oidc {
    issuer_uri = "https://token.actions.githubusercontent.com"
  }

  attribute_mapping = {
    "google.subject"       = "assertion.sub"
    "attribute.repository" = "assertion.repository"
  }

  # Reject tokens from any other repo.
  attribute_condition = "assertion.repository == \"${var.github_repo}\""
}

# 3. Deployer service account — what GitHub Actions acts as in GCP.
resource "google_service_account" "deployer" {
  account_id   = "${var.name}-deployer"
  display_name = "GitHub Actions deployer"
}

# Let our repo's workflows act as the deployer SA.
resource "google_service_account_iam_member" "deployer_wif" {
  service_account_id = google_service_account.deployer.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "principalSet://iam.googleapis.com/${google_iam_workload_identity_pool.github.name}/attribute.repository/${var.github_repo}"
}

# --- Deployer permissions (least privilege) ---

# Push images to our Artifact Registry repo only.
resource "google_artifact_registry_repository_iam_member" "deployer_push" {
  location   = google_artifact_registry_repository.app.location
  repository = google_artifact_registry_repository.app.name
  role       = "roles/artifactregistry.writer"
  member     = "serviceAccount:${google_service_account.deployer.email}"
}

# Deploy new revisions to our Cloud Run service only.
resource "google_cloud_run_v2_service_iam_member" "deployer_run" {
  name     = google_cloud_run_v2_service.app.name
  location = google_cloud_run_v2_service.app.location
  role     = "roles/run.developer"
  member   = "serviceAccount:${google_service_account.deployer.email}"
}

# Allow the deployer to launch Cloud Run as the runtime SA.
resource "google_service_account_iam_member" "deployer_act_as_runtime" {
  service_account_id = google_service_account.cloudrun.name
  role               = "roles/iam.serviceAccountUser"
  member             = "serviceAccount:${google_service_account.deployer.email}"
}
