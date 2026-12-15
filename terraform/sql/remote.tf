# Reads outputs from other folders' state files (read-only).

# Outputs of the vpc/ folder
data "terraform_remote_state" "vpc" {
  backend = "gcs" # The state is stored in a GCS bucket

  # Where to find that state file
  config = {
    bucket = "gold-gadget-457322-s4-tfstate" # Bucket that holds all state files
    prefix = "gcp-practice/vpc"              # State of the vpc/ folder
  }
}

# Outputs of the secrets/ folder
data "terraform_remote_state" "secrets" {
  backend = "gcs" # The state is stored in a GCS bucket

  # Where to find that state file
  config = {
    bucket = "gold-gadget-457322-s4-tfstate" # Bucket that holds all state files
    prefix = "gcp-practice/secrets"          # State of the secrets/ folder
  }
}
