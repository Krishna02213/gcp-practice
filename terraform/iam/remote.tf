# Reads outputs from other folders' state files (read-only).

# Outputs of the secrets/ folder
data "terraform_remote_state" "secrets" {
  backend = "gcs" # The state is stored in a GCS bucket

  # Where to find that state file
  config = {
    bucket = "gold-gadget-457322-s4-tfstate" # Bucket that holds all state files
    prefix = "gcp-practice/secrets"          # State of the secrets/ folder
  }
}

# Outputs of the bucket/ folder
data "terraform_remote_state" "bucket" {
  backend = "gcs" # The state is stored in a GCS bucket

  # Where to find that state file
  config = {
    bucket = "gold-gadget-457322-s4-tfstate" # Bucket that holds all state files
    prefix = "gcp-practice/bucket"           # State of the bucket/ folder
  }
}
