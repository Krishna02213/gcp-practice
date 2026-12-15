# Values printed after apply, which other folders can read from this state.

# Name of the Cloud Run service (used by load-balancer/ and github-actions/)
output "service_name" {
  value = google_cloud_run_v2_service.app.name
}

# Region of the service (used by github-actions/)
output "service_location" {
  value = google_cloud_run_v2_service.app.location
}

# Cloud Run's own URL (blocked from the internet by the ingress setting)
output "cloudrun_url" {
  value = google_cloud_run_v2_service.app.uri
}
