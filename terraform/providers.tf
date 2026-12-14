# Terraform + provider setup, and where state is stored.

terraform {
  required_version = ">= 1.6"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 7.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }

  # Remote state: stored in the GCS bucket we created by hand in Step 3.
  backend "gcs" {
    bucket = "gold-gadget-457322-s4-tfstate"
    prefix = "gcp-practice"
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}
