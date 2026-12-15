# Values printed after `terraform apply`.

# List of the APIs this folder turned on
output "enabled_apis" {
  value = sort([for api in google_project_service.apis : api.service]) # Read from main.tf
}
