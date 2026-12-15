# Values printed after apply, which other folders can read from this state.

# Full provider name (goes in the GitHub variable WIF_PROVIDER)
output "wif_provider" {
  value = google_iam_workload_identity_pool_provider.github.name
}

# Deployer account email (goes in the GitHub variable DEPLOYER_SA)
output "deployer_service_account" {
  value = google_service_account.deployer.email
}
