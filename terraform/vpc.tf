# Network: VPC, subnet in Mumbai, and the private link Google-managed
# services (Cloud SQL, Redis) use to get private IPs inside our VPC.

# 1. The VPC — our own private network in GCP.
resource "google_compute_network" "vpc" {
  name                    = "${var.name}-vpc" # Network name: gcp-practice-vpc
  auto_create_subnetworks = false             # we create our own subnet below

  depends_on = [google_project_service.apis] # Wait until the APIs are enabled
}

# 2. Subnet in asia-south1 (Mumbai). Cloud Run will get IPs from here.
resource "google_compute_subnetwork" "subnet" {
  name                     = "${var.name}-subnet"          # Subnet name: gcp-practice-subnet
  region                   = var.region                    # A subnet lives in one region
  network                  = google_compute_network.vpc.id # The VPC it belongs to
  ip_cidr_range            = "10.10.0.0/24"                # 256 IPs: 10.10.0.0 – 10.10.0.255
  private_ip_google_access = true                          # reach Google APIs without public IPs
}

# 3. Reserve an IP range for Google-managed services (Cloud SQL, Redis).
resource "google_compute_global_address" "private_services" {
  name          = "${var.name}-private-services" # Name of the reserved range
  purpose       = "VPC_PEERING"                  # Reserved for peering with Google's network
  address_type  = "INTERNAL"                     # Private addresses, not public ones
  prefix_length = 16                             # 10.20.0.0/16
  address       = "10.20.0.0"                    # First address of the range
  network       = google_compute_network.vpc.id  # The VPC it is reserved in
}

# 4. Connect (peer) our VPC with Google's service network using that range.
resource "google_service_networking_connection" "private_services" {
  network = google_compute_network.vpc.id      # Our side of the connection
  service = "servicenetworking.googleapis.com" # Google's side of the connection
  # Google picks private IPs from the range in step 3
  reserved_peering_ranges = [google_compute_global_address.private_services.name]
}
