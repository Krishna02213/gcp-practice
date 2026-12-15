# Terraform + provider setup, and where state is stored.

# Settings for Terraform itself
terraform {
  required_version = ">= 1.6" # Minimum Terraform version

  # Plugins Terraform downloads during `terraform init`
  required_providers {
    # Plugin that creates GCP resources
    google = {
      source  = "hashicorp/google" # Where to download it from
      version = "~> 7.0"           # Any 7.x version
    }
    # Plugin that generates random values (our DB password)
    random = {
      source  = "hashicorp/random" # Where to download it from
      version = "~> 3.6"           # 3.6 or newer, but below 4.0
    }
  }

  # Remote state: stored in the GCS bucket we created by hand in Step 3.
  backend "gcs" {
    bucket = "gold-gadget-457322-s4-tfstate" # Bucket that holds the state file
    prefix = "gcp-practice"                  # Folder inside the bucket
  }
}

# Default settings for every Google resource
provider "google" {
  project = var.project_id # Project to create resources in
  region  = var.region     # Default region
}
