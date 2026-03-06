variable "context" {
  description = "CloudPosse label context passed from root module"
  type        = any
}

variable "blueprint_id" {
  description = "Lightsail blueprint ID for OpenClaw"
  type        = string
  default     = "openclaw_ls_1_0"
}

variable "bundle_id" {
  description = "Lightsail bundle ID (instance size). medium_3_0 = 4GB RAM, 2 vCPUs, 80GB disk"
  type        = string
  default     = "medium_3_0"
}

variable "availability_zone" {
  description = "Availability zone for the instance"
  type        = string
}

variable "tailscale_auth_key" {
  description = "Tailscale auth key for joining the tailnet. Generate at https://login.tailscale.com/admin/settings/keys"
  type        = string
  sensitive   = true
}
