# Global HTTPS Load Balancer in front of Cloud Run.
# Flow: DNS -> static IP -> forwarding rule -> HTTPS proxy (+SSL cert)
#       -> URL map -> backend service -> serverless NEG -> Cloud Run

# 1. Static public IP — your domain's A record points here.
resource "google_compute_global_address" "lb_ip" {
  name = "${var.name}-lb-ip"

  depends_on = [google_project_service.apis]
}

# 2. Serverless NEG — a "pointer" that tells the LB where Cloud Run is.
resource "google_compute_region_network_endpoint_group" "cloudrun_neg" {
  name                  = "${var.name}-neg"
  region                = var.region
  network_endpoint_type = "SERVERLESS"

  cloud_run {
    service = google_cloud_run_v2_service.app.name
  }
}

# 3. Backend service — the group of backends the LB sends traffic to.
resource "google_compute_backend_service" "app" {
  name                  = "${var.name}-backend"
  load_balancing_scheme = "EXTERNAL_MANAGED"
  protocol              = "HTTPS"

  backend {
    group = google_compute_region_network_endpoint_group.cloudrun_neg.id
  }
}

# 4. URL map — routing rules (everything -> our backend).
resource "google_compute_url_map" "https" {
  name            = "${var.name}-urlmap"
  default_service = google_compute_backend_service.app.id
}

# 5. Google-managed SSL certificate for the domain (free, auto-renews).
resource "google_compute_managed_ssl_certificate" "cert" {
  name = "${var.name}-cert"

  managed {
    domains = [var.domain]
  }
}

# 6. HTTPS proxy — terminates SSL using the cert, then uses the URL map.
resource "google_compute_target_https_proxy" "https" {
  name             = "${var.name}-https-proxy"
  url_map          = google_compute_url_map.https.id
  ssl_certificates = [google_compute_managed_ssl_certificate.cert.id]
}

# 7. Forwarding rule — listens on IP:443 and sends to the HTTPS proxy.
resource "google_compute_global_forwarding_rule" "https" {
  name                  = "${var.name}-https"
  load_balancing_scheme = "EXTERNAL_MANAGED"
  ip_address            = google_compute_global_address.lb_ip.id
  port_range            = "443"
  target                = google_compute_target_https_proxy.https.id
}

# --- HTTP (port 80) -> redirect to HTTPS ---

resource "google_compute_url_map" "http_redirect" {
  name = "${var.name}-http-redirect"

  default_url_redirect {
    https_redirect = true
    strip_query    = false
  }
}

resource "google_compute_target_http_proxy" "http" {
  name    = "${var.name}-http-proxy"
  url_map = google_compute_url_map.http_redirect.id
}

resource "google_compute_global_forwarding_rule" "http" {
  name                  = "${var.name}-http"
  load_balancing_scheme = "EXTERNAL_MANAGED"
  ip_address            = google_compute_global_address.lb_ip.id
  port_range            = "80"
  target                = google_compute_target_http_proxy.http.id
}
