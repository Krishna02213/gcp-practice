# Cloud Run: runs our app container, connected to the VPC so it can
# reach Cloud SQL and Redis on their private IPs.

resource "google_cloud_run_v2_service" "app" {
  name     = "${var.name}-app"
  location = var.region

  # Who can reach the service: only the load balancer (and internal VPC
  # traffic). The public run.app URL is blocked, so all users must come
  # through DNS -> LB.
  ingress = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"

  deletion_protection = false # lets `terraform destroy` remove it

  template {
    service_account = google_service_account.cloudrun.email

    # Scaling policy
    scaling {
      min_instance_count = 0 # scale to zero when idle (saves money)
      max_instance_count = 3
    }

    # Direct VPC egress: Cloud Run gets an IP in our subnet.
    vpc_access {
      network_interfaces {
        network    = google_compute_network.vpc.id
        subnetwork = google_compute_subnetwork.subnet.id
      }
      egress = "PRIVATE_RANGES_ONLY" # only private IPs (10.x) go via the VPC
    }

    containers {
      # First image is pushed by hand; GitHub Actions updates it after this.
      image = "${var.region}-docker.pkg.dev/${var.project_id}/${google_artifact_registry_repository.app.repository_id}/app:v1"

      ports {
        container_port = 8080
      }

      # --- Environment variables ---
      env {
        name  = "DB_HOST"
        value = google_sql_database_instance.postgres.private_ip_address
      }
      env {
        name  = "DB_NAME"
        value = google_sql_database.app.name
      }
      env {
        name  = "DB_USER"
        value = google_sql_user.app.name
      }
      env {
        name  = "REDIS_HOST"
        value = google_redis_instance.cache.host
      }
      env {
        name  = "REDIS_PORT"
        value = tostring(google_redis_instance.cache.port)
      }
      env {
        name  = "BUCKET_NAME"
        value = google_storage_bucket.app_files.name
      }

      # --- Secret (read from Secret Manager at startup) ---
      env {
        name = "DB_PASSWORD"
        value_source {
          secret_key_ref {
            secret  = google_secret_manager_secret.db_password.secret_id
            version = "latest"
          }
        }
      }
    }
  }

  # GitHub Actions will deploy new images; don't let Terraform revert them.
  lifecycle {
    ignore_changes = [
      template[0].containers[0].image,
      client,
      client_version,
    ]
  }

  depends_on = [
    google_secret_manager_secret_version.db_password,
    google_secret_manager_secret_iam_member.cloudrun_db_password,
  ]
}

# Allow anyone to call the service (no Google login needed).
# Access is limited later by the ingress setting (LB only).
resource "google_cloud_run_v2_service_iam_member" "public" {
  name     = google_cloud_run_v2_service.app.name
  location = google_cloud_run_v2_service.app.location
  role     = "roles/run.invoker"
  member   = "allUsers"
}
