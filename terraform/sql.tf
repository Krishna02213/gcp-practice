# Cloud SQL: managed PostgreSQL, private IP only (inside our VPC).

resource "google_sql_database_instance" "postgres" {
  name             = "${var.name}-pg"
  region           = var.region
  database_version = "POSTGRES_16"

  settings {
    edition           = "ENTERPRISE"  # standard edition (allows small tiers)
    tier              = "db-f1-micro" # smallest/cheapest machine
    availability_type = "ZONAL"       # single zone (no HA) — fine for practice
    disk_size         = 10            # GB

    ip_configuration {
      ipv4_enabled    = false                         # NO public IP
      private_network = google_compute_network.vpc.id # private IP in our VPC
    }

    backup_configuration {
      enabled = false # practice project — no backups
    }
  }

  deletion_protection = false # lets `terraform destroy` remove it later

  # The VPC ↔ Google peering must exist before a private IP can be assigned.
  depends_on = [google_service_networking_connection.private_services]
}

# A database inside the instance.
resource "google_sql_database" "app" {
  name     = "appdb"
  instance = google_sql_database_instance.postgres.name
}

# Random strong password for the app user.
resource "random_password" "db" {
  length  = 24
  special = false
}

# The DB user the app logs in as.
resource "google_sql_user" "app" {
  name     = "appuser"
  instance = google_sql_database_instance.postgres.name
  password = random_password.db.result
}
