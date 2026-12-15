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

# Outputs of the artifact-registry/ folder
data "terraform_remote_state" "artifact_registry" {
  backend = "gcs" # The state is stored in a GCS bucket

  # Where to find that state file
  config = {
    bucket = "gold-gadget-457322-s4-tfstate"  # Bucket that holds all state files
    prefix = "gcp-practice/artifact-registry" # State of the artifact-registry/ folder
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

# Outputs of the secrets/ folder
data "terraform_remote_state" "secrets" {
  backend = "gcs" # The state is stored in a GCS bucket

  # Where to find that state file
  config = {
    bucket = "gold-gadget-457322-s4-tfstate" # Bucket that holds all state files
    prefix = "gcp-practice/secrets"          # State of the secrets/ folder
  }
}

# Outputs of the sql/ folder
data "terraform_remote_state" "sql" {
  backend = "gcs" # The state is stored in a GCS bucket

  # Where to find that state file
  config = {
    bucket = "gold-gadget-457322-s4-tfstate" # Bucket that holds all state files
    prefix = "gcp-practice/sql"              # State of the sql/ folder
  }
}

# Outputs of the redis/ folder
data "terraform_remote_state" "redis" {
  backend = "gcs" # The state is stored in a GCS bucket

  # Where to find that state file
  config = {
    bucket = "gold-gadget-457322-s4-tfstate" # Bucket that holds all state files
    prefix = "gcp-practice/redis"            # State of the redis/ folder
  }
}

# Outputs of the iam/ folder
data "terraform_remote_state" "iam" {
  backend = "gcs" # The state is stored in a GCS bucket

  # Where to find that state file
  config = {
    bucket = "gold-gadget-457322-s4-tfstate" # Bucket that holds all state files
    prefix = "gcp-practice/iam"              # State of the iam/ folder
  }
}
