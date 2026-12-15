# Values printed after apply, which other folders can read from this state.

# Public IP of the load balancer (use it in the DNS A record)
output "lb_ip" {
  value = google_compute_global_address.lb_ip.address
}

# Address users open in the browser
output "app_url" {
  value = "https://${var.domain}"
}
