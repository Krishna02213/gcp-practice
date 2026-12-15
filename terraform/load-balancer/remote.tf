# Reads outputs from other folders' state files (read-only).

# Outputs of the cloudrun/ folder
data "terraform_remote_state" "cloudrun" {
  backend = "gcs" # The state is stored in a GCS bucket

  # Where to find that state file
  config = {
    bucket = "gold-gadget-457322-s4-tfstate" # Bucket that holds all state files
    prefix = "gcp-practice/cloudrun"         # State of the cloudrun/ folder
  }
}
