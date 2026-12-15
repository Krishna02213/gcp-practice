# Global HTTPS Load Balancer in front of Cloud Run.
# Flow: DNS -> static IP -> forwarding rule -> HTTPS proxy (+SSL cert)
#       -> URL map -> backend service -> serverless NEG -> Cloud Run

# 1. Static public IP — your domain's A record points here.
resource "google_compute_global_address" "lb_ip" {
  name = "${var.name}-lb-ip" # Name of the IP: gcp-practice-lb-ip

  depends_on = [google_project_service.apis] # Wait until the APIs are enabled
}

# 2. Serverless NEG — a "pointer" that tells the LB where Cloud Run is.
resource "google_compute_region_network_endpoint_group" "cloudrun_neg" {
  name                  = "${var.name}-neg" # Name of the NEG
  region                = var.region        # Must be the same region as Cloud Run
  network_endpoint_type = "SERVERLESS"      # Backend is serverless (not virtual machines)

  # The serverless product it points to
  cloud_run {
    service = google_cloud_run_v2_service.app.name # Our Cloud Run service
  }
}

# 3. Backend service — the group of backends the LB sends traffic to.
resource "google_compute_backend_service" "app" {
  name                  = "${var.name}-backend" # Name of the backend service
  load_balancing_scheme = "EXTERNAL_MANAGED"    # Public, modern global load balancer
  protocol              = "HTTPS"               # Protocol used between the LB and the backend

  # One backend in the group
  backend {
    group = google_compute_region_network_endpoint_group.cloudrun_neg.id # The NEG from step 2
  }
}

# 4. URL map — routing rules (everything -> our backend).
resource "google_compute_url_map" "https" {
  name = "${var.name}-urlmap" # Name of the URL map
  # Where requests go when no other rule matches
  default_service = google_compute_backend_service.app.id
}

# 5. Google-managed SSL certificate for the domain (free, auto-renews).
resource "google_compute_managed_ssl_certificate" "cert" {
  name = "${var.name}-cert" # Name of the certificate

  # Google issues and renews it for us
  managed {
    domains = [var.domain] # Domain the certificate covers
  }
}

# 6. HTTPS proxy — terminates SSL using the cert, then uses the URL map.
resource "google_compute_target_https_proxy" "https" {
  name    = "${var.name}-https-proxy"       # Name of the proxy
  url_map = google_compute_url_map.https.id # Routing rules to follow (step 4)
  # Certificate to show browsers (step 5)
  ssl_certificates = [google_compute_managed_ssl_certificate.cert.id]
}

# 7. Forwarding rule — listens on IP:443 and sends to the HTTPS proxy.
resource "google_compute_global_forwarding_rule" "https" {
  name                  = "${var.name}-https"                    # Name of the rule
  load_balancing_scheme = "EXTERNAL_MANAGED"                     # Must match the backend service
  ip_address            = google_compute_global_address.lb_ip.id # Listen on our static IP (step 1)
  port_range            = "443"                                  # Standard HTTPS port
  # Send traffic to the HTTPS proxy (step 6)
  target = google_compute_target_https_proxy.https.id
}

# --- HTTP (port 80) -> redirect to HTTPS ---

# URL map that only redirects; it never reaches the app
resource "google_compute_url_map" "http_redirect" {
  name = "${var.name}-http-redirect" # Name of the redirect map

  # Apply this redirect to every request
  default_url_redirect {
    https_redirect = true  # Change http:// to https://
    strip_query    = false # Keep the ?key=value part of the URL
  }
}

# HTTP proxy that uses the redirect map
resource "google_compute_target_http_proxy" "http" {
  name    = "${var.name}-http-proxy"                # Name of the proxy
  url_map = google_compute_url_map.http_redirect.id # Use the redirect map above
}

# HTTP entry point
resource "google_compute_global_forwarding_rule" "http" {
  name                  = "${var.name}-http"                       # Name of the rule
  load_balancing_scheme = "EXTERNAL_MANAGED"                       # Same load balancer type as HTTPS
  ip_address            = google_compute_global_address.lb_ip.id   # Same static IP as HTTPS
  port_range            = "80"                                     # Standard HTTP port
  target                = google_compute_target_http_proxy.http.id # Send traffic to the HTTP proxy
}
