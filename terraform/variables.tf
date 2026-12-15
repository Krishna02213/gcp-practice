# Inputs used across all .tf files.

# The GCP project everything is created in
variable "project_id" {
  description = "GCP project ID"        # Explains what the variable is for
  type        = string                  # Must be text
  default     = "gold-gadget-457322-s4" # Used when no other value is given
}

# The GCP region to use
variable "region" {
  description = "Region for all regional resources (Mumbai)" # Explains what the variable is for
  type        = string                                       # Must be text
  default     = "asia-south1"                                # Mumbai
}

# The website's domain name
variable "domain" {
  # Explains what the variable is for
  description = "Domain that points to the load balancer (DNS in Cloudflare)"
  type        = string                    # Must be text
  default     = "krishnasenportfolio.win" # Used for the SSL certificate and app URL
}

# Common prefix that keeps resource names consistent
variable "name" {
  description = "Prefix used in resource names" # Explains what the variable is for
  type        = string                          # Must be text
  default     = "gcp-practice"                  # Gives names like gcp-practice-vpc
}

# The only GitHub repo trusted to deploy
variable "github_repo" {
  description = "GitHub repo allowed to deploy (owner/name)" # Explains what the variable is for
  type        = string                                       # Must be text
  default     = "Krishna02213/gcp-practice"                  # Format: owner/repo
}
