# Memorystore: managed Redis, private IP only (inside our VPC).

resource "google_redis_instance" "cache" {
  name           = "${var.name}-redis"
  region         = var.region
  tier           = "BASIC" # single node, no replica — fine for practice
  memory_size_gb = 1       # smallest size
  redis_version  = "REDIS_7_2"

  # Use the same private range (10.20.0.0/16) that Cloud SQL uses.
  authorized_network = google_compute_network.vpc.id
  connect_mode       = "PRIVATE_SERVICE_ACCESS"

  depends_on = [google_service_networking_connection.private_services]
}
