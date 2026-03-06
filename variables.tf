variable "region" {
  description = "AWS region"
  type        = string
  default     = "eu-west-1"
}

variable "aws_profile" {
  description = "AWS CLI profile to use"
  type        = string
  default     = "apro-datalake-sandbox"
}

variable "aws_account_id" {
  description = "AWS account ID — provider will refuse to operate on any other account"
  type        = string
  default     = "515966504419"
}

# --- CloudPosse label inputs ---

variable "namespace" {
  description = "Namespace (e.g., organization abbreviation) for globally unique names"
  type        = string
}

variable "environment" {
  description = "Environment (e.g., sandbox, prod)"
  type        = string
}

variable "name" {
  description = "Application name (e.g., openclaw)"
  type        = string
}

# --- Module-specific inputs ---

variable "availability_zone" {
  description = "Availability zone for the instance"
  type        = string
  default     = "eu-west-1a"
}

variable "bundle_id" {
  description = "Lightsail bundle ID"
  type        = string
  default     = "medium_3_0"
}

variable "tailscale_auth_key" {
  description = "Tailscale auth key for joining the tailnet"
  type        = string
  sensitive   = true
}
