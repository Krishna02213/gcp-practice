# Values printed after `terraform apply`.

# Name of our VPC
output "vpc_name" {
  value = google_compute_network.vpc.name # Read from vpc.tf
}

# Name of our subnet
output "subnet_name" {
  value = google_compute_subnetwork.subnet.name # Read from vpc.tf
}

# Private IP of the database
output "sql_private_ip" {
  value = google_sql_database_instance.postgres.private_ip_address # Read from sql.tf
}

# Private IP of Redis
output "redis_host" {
  value = google_redis_instance.cache.host # Read from redis.tf
}

# Name of the file bucket
output "bucket_name" {
  value = google_storage_bucket.app_files.name # Read from gcs.tf
}

# Address to push Docker images to
output "image_repo" {
  # Built as region + project + repository
  value = "${var.region}-docker.pkg.dev/${var.project_id}/${google_artifact_registry_repository.app.repository_id}"
}

# Email of the account Cloud Run runs as
output "cloudrun_service_account" {
  value = google_service_account.cloudrun.email # Read from iam.tf
}

# Cloud Run's own URL (blocked from the internet by the ingress setting)
output "cloudrun_url" {
  value = google_cloud_run_v2_service.app.uri # Read from cloudrun.tf
}

# Public IP of the load balancer (use it in the DNS A record)
output "lb_ip" {
  value = google_compute_global_address.lb_ip.address # Read from lb.tf
}

# Address users open in the browser
output "app_url" {
  value = "https://${var.domain}" # Built from the domain variable
}

# Full provider name (goes in the GitHub variable WIF_PROVIDER)
output "wif_provider" {
  value = google_iam_workload_identity_pool_provider.github.name # Read from github_actions.tf
}

# Deployer account email (goes in the GitHub variable DEPLOYER_SA)
output "deployer_service_account" {
  value = google_service_account.deployer.email # Read from github_actions.tf
}
