# Cloud SQL: managed PostgreSQL, private IP only (inside our VPC).
# Apply first: vpc/, secrets/.

# The database server
resource "google_sql_database_instance" "postgres" {
  name             = "${var.name}-pg" # Server name: gcp-practice-pg
  region           = var.region       # Same region as Cloud Run
  database_version = "POSTGRES_16"    # PostgreSQL version 16

  # Machine size, disk, network and backups
  settings {
    edition           = "ENTERPRISE"  # standard edition (allows small tiers)
    tier              = "db-f1-micro" # smallest/cheapest machine
    availability_type = "ZONAL"       # single zone (no HA) — fine for practice
    disk_size         = 10            # GB

    # How the server can be reached
    ip_configuration {
      ipv4_enabled    = false                                          # NO public IP
      private_network = data.terraform_remote_state.vpc.outputs.vpc_id # private IP in our VPC
    }

    # Automatic backups
    backup_configuration {
      enabled = false # practice project — no backups
    }
  }

  deletion_protection = false # lets `terraform destroy` remove it later
}

# A database inside the instance.
resource "google_sql_database" "app" {
  name     = "appdb"                                    # Database name
  instance = google_sql_database_instance.postgres.name # Server it lives on
}

# The DB user the app logs in as.
resource "google_sql_user" "app" {
  name     = "appuser"                                               # Login name
  instance = google_sql_database_instance.postgres.name              # Server the user belongs to
  password = data.terraform_remote_state.secrets.outputs.db_password # The random password from secrets/
}
