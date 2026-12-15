# Values printed after apply, which other folders can read from this state.

# Email of the account Cloud Run runs as (used by cloudrun/)
output "cloudrun_sa_email" {
  value = google_service_account.cloudrun.email
}

# Full name of that account (used by github-actions/)
output "cloudrun_sa_name" {
  value = google_service_account.cloudrun.name
}
