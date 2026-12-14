# Inputs used across all .tf files.

variable "project_id" {
  description = "GCP project ID"
  type        = string
  default     = "gold-gadget-457322-s4"
}

variable "region" {
  description = "Region for all regional resources (Mumbai)"
  type        = string
  default     = "asia-south1"
}

variable "domain" {
  description = "Domain that points to the load balancer (DNS in Cloudflare)"
  type        = string
  default     = "krishnasenportfolio.win"
}

variable "name" {
  description = "Prefix used in resource names"
  type        = string
  default     = "gcp-practice"
}

variable "github_repo" {
  description = "GitHub repo allowed to deploy (owner/name)"
  type        = string
  default     = "Krishna02213/gcp-practice"
}
