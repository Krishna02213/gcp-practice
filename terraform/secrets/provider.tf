# Terraform + provider setup for the secrets folder, and where its state is stored.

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

  # Remote state: same bucket for every folder, but a different prefix for each.
  backend "gcs" {
    bucket = "gold-gadget-457322-s4-tfstate" # Bucket that holds all state files
    prefix = "gcp-practice/secrets"          # This folder's own state
  }
}

# Default settings for every Google resource
provider "google" {
  project = var.project_id # Project to create resources in
  region  = var.region     # Default region
}
