# Values printed after `terraform apply`.

output "vpc_name" {
  value = google_compute_network.vpc.name
}

output "subnet_name" {
  value = google_compute_subnetwork.subnet.name
}

output "sql_private_ip" {
  value = google_sql_database_instance.postgres.private_ip_address
}

output "redis_host" {
  value = google_redis_instance.cache.host
}

output "bucket_name" {
  value = google_storage_bucket.app_files.name
}

output "image_repo" {
  value = "${var.region}-docker.pkg.dev/${var.project_id}/${google_artifact_registry_repository.app.repository_id}"
}

output "cloudrun_service_account" {
  value = google_service_account.cloudrun.email
}

output "cloudrun_url" {
  value = google_cloud_run_v2_service.app.uri
}

output "lb_ip" {
  value = google_compute_global_address.lb_ip.address
}

output "app_url" {
  value = "https://${var.domain}"
}

output "wif_provider" {
  value = google_iam_workload_identity_pool_provider.github.name
}

output "deployer_service_account" {
  value = google_service_account.deployer.email
}
