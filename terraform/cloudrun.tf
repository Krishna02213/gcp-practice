# Cloud Run: runs our app container, connected to the VPC so it can
# reach Cloud SQL and Redis on their private IPs.

# The Cloud Run service itself
resource "google_cloud_run_v2_service" "app" {
  name     = "${var.name}-app" # Service name: gcp-practice-app
  location = var.region        # Region the service runs in

  # Who can reach the service: only the load balancer (and internal VPC
  # traffic). The public run.app URL is blocked, so all users must come
  # through DNS -> LB.
  ingress = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"

  deletion_protection = false # lets `terraform destroy` remove it

  # Template: settings used for every new revision (version) of the app
  template {
    # Identity the app runs as (defined in iam.tf)
    service_account = google_service_account.cloudrun.email

    # Scaling policy
    scaling {
      min_instance_count = 0 # scale to zero when idle (saves money)
      max_instance_count = 3 # Never run more than 3 copies (caps the cost)
    }

    # Direct VPC egress: Cloud Run gets an IP in our subnet.
    vpc_access {
      # Which network and subnet to attach to
      network_interfaces {
        network    = google_compute_network.vpc.id       # Our VPC (defined in vpc.tf)
        subnetwork = google_compute_subnetwork.subnet.id # Our subnet inside that VPC
      }
      egress = "PRIVATE_RANGES_ONLY" # only private IPs (10.x) go via the VPC
    }

    # The container that runs our app
    containers {
      # First image is pushed by hand; GitHub Actions updates it after this.
      image = "${var.region}-docker.pkg.dev/${var.project_id}/${google_artifact_registry_repository.app.repository_id}/app:v1"

      # Port that Cloud Run sends requests to
      ports {
        container_port = 8080 # Must match the port server.js listens on
      }

      # --- Environment variables ---
      # Database address
      env {
        name = "DB_HOST" # Variable name the app reads
        # Private IP of the Cloud SQL instance
        value = google_sql_database_instance.postgres.private_ip_address
      }
      # Database name
      env {
        name  = "DB_NAME"                    # Variable name the app reads
        value = google_sql_database.app.name # Name of the database created in sql.tf
      }
      # Database user
      env {
        name  = "DB_USER"                # Variable name the app reads
        value = google_sql_user.app.name # User created in sql.tf
      }
      # Redis address
      env {
        name  = "REDIS_HOST"                     # Variable name the app reads
        value = google_redis_instance.cache.host # Private IP of the Redis instance
      }
      # Redis port
      env {
        name = "REDIS_PORT" # Variable name the app reads
        # Port converted from number to text (env vars are text)
        value = tostring(google_redis_instance.cache.port)
      }
      # Storage bucket name
      env {
        name  = "BUCKET_NAME"                        # Variable name the app reads
        value = google_storage_bucket.app_files.name # Bucket created in gcs.tf
      }

      # --- Secret (read from Secret Manager at startup) ---
      # Database password
      env {
        name = "DB_PASSWORD" # Variable name the app reads
        # Take the value from somewhere else instead of writing it here
        value_source {
          # Point to a secret in Secret Manager
          secret_key_ref {
            secret  = google_secret_manager_secret.db_password.secret_id # Which secret to read
            version = "latest"                                           # Use the newest version of the secret
          }
        }
      }
    }
  }

  # GitHub Actions will deploy new images; don't let Terraform revert them.
  # Lifecycle: special rules for how Terraform handles changes
  lifecycle {
    # Terraform ignores differences in these fields
    ignore_changes = [
      template[0].containers[0].image, # Image tag (changed by each GitHub deploy)
      client,                          # Name of the tool that last deployed
      client_version,                  # Version of that tool
    ]
  }

  # Create these first, or the app can't read its password at startup
  depends_on = [
    google_secret_manager_secret_version.db_password, # The password value must exist
    # The app must have permission to read it
    google_secret_manager_secret_iam_member.cloudrun_db_password,
  ]
}

# Allow anyone to call the service (no Google login needed).
# Access is limited later by the ingress setting (LB only).
# An IAM rule attached to the service
resource "google_cloud_run_v2_service_iam_member" "public" {
  name     = google_cloud_run_v2_service.app.name     # Which service the rule is for
  location = google_cloud_run_v2_service.app.location # Region of that service
  role     = "roles/run.invoker"                      # Permission to call (invoke) the service
  member   = "allUsers"                               # Everyone, even without a Google account
}
