variable "instance_name" {
  description = "Name of the Lightsail instance (must be unique per region)"
  type        = string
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

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default     = {}
}
