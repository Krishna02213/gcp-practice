# Values other folders read from this folder's state.

# ID of our VPC (used by sql/, redis/ and cloudrun/)
output "vpc_id" {
  value = google_compute_network.vpc.id # Read from main.tf
}

# Name of our VPC
output "vpc_name" {
  value = google_compute_network.vpc.name # Read from main.tf
}

# ID of our subnet (used by cloudrun/)
output "subnet_id" {
  value = google_compute_subnetwork.subnet.id # Read from main.tf
}

# Name of our subnet
output "subnet_name" {
  value = google_compute_subnetwork.subnet.name # Read from main.tf
}
