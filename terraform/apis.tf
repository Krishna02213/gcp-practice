# Turn on every GCP API this project needs.
# A GCP service can't be used until its API is enabled in the project.

locals {
  apis = [
    "compute.googleapis.com",              # VPC, subnets, load balancer
    "servicenetworking.googleapis.com",    # private IP link for Cloud SQL
    "vpcaccess.googleapis.com",            # serverless VPC access
    "run.googleapis.com",                  # Cloud Run
    "artifactregistry.googleapis.com",     # Docker image registry
    "cloudbuild.googleapis.com",           # image builds
    "sqladmin.googleapis.com",             # Cloud SQL
    "redis.googleapis.com",                # Memorystore Redis
    "secretmanager.googleapis.com",        # secrets (DB password)
    "iam.googleapis.com",                  # service accounts
    "iamcredentials.googleapis.com",       # GitHub Actions keyless auth
    "sts.googleapis.com",                  # GitHub Actions keyless auth
    "cloudresourcemanager.googleapis.com", # project-level IAM
    "certificatemanager.googleapis.com",   # SSL certs for the LB
  ]
}

resource "google_project_service" "apis" {
  for_each = toset(local.apis)

  service            = each.value
  disable_on_destroy = false # keep APIs on after `terraform destroy`
}
