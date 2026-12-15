# Keyless login for GitHub Actions (Workload Identity Federation).
# GitHub gives each workflow run a short-lived signed token (OIDC).
# GCP trusts tokens from OUR repo only, and swaps them for temporary
# GCP credentials — so no JSON key is ever stored in GitHub.
# Apply first: artifact-registry/, iam/, cloudrun/.

# 1. Identity pool — a container for external identities.
resource "google_iam_workload_identity_pool" "github" {
  workload_identity_pool_id = "github-pool"    # Unique ID of the pool
  display_name              = "GitHub Actions" # Name shown in the console
}

# 2. Provider — trusts GitHub's token issuer, only for our repo.
resource "google_iam_workload_identity_pool_provider" "github" {
  # The pool this provider belongs to
  workload_identity_pool_id          = google_iam_workload_identity_pool.github.workload_identity_pool_id
  workload_identity_pool_provider_id = "github-provider" # Unique ID of the provider
  display_name                       = "GitHub OIDC"     # Name shown in the console

  # OIDC: the standard GitHub uses to prove who it is
  oidc {
    issuer_uri = "https://token.actions.githubusercontent.com" # GitHub's token issuer URL
  }

  # Copy fields from GitHub's token (assertion) into GCP attributes
  attribute_mapping = {
    "google.subject"       = "assertion.sub"        # Unique ID of the caller (repo + branch)
    "attribute.repository" = "assertion.repository" # Repo name, e.g. owner/repo
  }

  # Reject tokens from any other repo.
  # Only accept tokens where the repo is ours
  attribute_condition = "assertion.repository == \"${var.github_repo}\""
}

# 3. Deployer service account — what GitHub Actions acts as in GCP.
resource "google_service_account" "deployer" {
  account_id   = "${var.name}-deployer"    # Becomes the first part of the account's email
  display_name = "GitHub Actions deployer" # Name shown in the console
}

# Let our repo's workflows act as the deployer SA.
# An IAM rule attached to the deployer account
resource "google_service_account_iam_member" "deployer_wif" {
  service_account_id = google_service_account.deployer.name # The account being used
  # Permission to act as this account through the pool
  role = "roles/iam.workloadIdentityUser"
  # Who gets it: any workflow from our GitHub repo
  member = "principalSet://iam.googleapis.com/${google_iam_workload_identity_pool.github.name}/attribute.repository/${var.github_repo}"
}

# --- Deployer permissions (least privilege) ---

# Push images to our Artifact Registry repo only.
# An IAM rule attached to the image repository
resource "google_artifact_registry_repository_iam_member" "deployer_push" {
  location   = data.terraform_remote_state.artifact_registry.outputs.location      # Region of the repository
  repository = data.terraform_remote_state.artifact_registry.outputs.repository_id # Which repository the rule is for
  role       = "roles/artifactregistry.writer"                                     # Permission to upload and download images
  # Who gets it: the deployer account
  member = "serviceAccount:${google_service_account.deployer.email}"
}

# Deploy new revisions to our Cloud Run service only.
# An IAM rule attached to the Cloud Run service
resource "google_cloud_run_v2_service_iam_member" "deployer_run" {
  name     = data.terraform_remote_state.cloudrun.outputs.service_name     # Which service the rule is for
  location = data.terraform_remote_state.cloudrun.outputs.service_location # Region of that service
  role     = "roles/run.developer"                                         # Permission to deploy and manage the service
  # Who gets it: the deployer account
  member = "serviceAccount:${google_service_account.deployer.email}"
}

# Allow the deployer to launch Cloud Run as the runtime SA.
# An IAM rule attached to the runtime account
resource "google_service_account_iam_member" "deployer_act_as_runtime" {
  service_account_id = data.terraform_remote_state.iam.outputs.cloudrun_sa_name # The account Cloud Run runs as
  role               = "roles/iam.serviceAccountUser"                           # Permission to attach this account to a service
  # Who gets it: the deployer account
  member = "serviceAccount:${google_service_account.deployer.email}"
}
