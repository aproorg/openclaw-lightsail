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

variable "instance_name" {
  description = "Name of the OpenClaw Lightsail instance"
  type        = string
}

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

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default     = {}
}
