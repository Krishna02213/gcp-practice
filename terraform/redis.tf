# Memorystore: managed Redis, private IP only (inside our VPC).

# Create one Redis instance
resource "google_redis_instance" "cache" {
  name           = "${var.name}-redis" # Instance name: gcp-practice-redis
  region         = var.region          # Same region as Cloud Run
  tier           = "BASIC"             # single node, no replica — fine for practice
  memory_size_gb = 1                   # smallest size
  redis_version  = "REDIS_7_2"         # Redis version 7.2

  # Use the same private range (10.20.0.0/16) that Cloud SQL uses.
  authorized_network = google_compute_network.vpc.id # Only this VPC can connect
  connect_mode       = "PRIVATE_SERVICE_ACCESS"      # Connect through the private peering link

  # The peering link must exist first
  depends_on = [google_service_networking_connection.private_services]
}
