output "instance_name" {
  description = "Name of the OpenClaw Lightsail instance"
  value       = module.openclaw.instance_name
}

output "static_ip" {
  description = "Static IP address for the OpenClaw dashboard"
  value       = module.openclaw.static_ip
}

output "instance_arn" {
  description = "ARN of the Lightsail instance"
  value       = module.openclaw.instance_arn
}

output "dashboard_url" {
  description = "URL for the OpenClaw dashboard"
  value       = module.openclaw.dashboard_url
}

output "post_deploy_instructions" {
  description = "Steps to complete after Terraform apply"
  value       = <<-EOT
    Post-deploy steps:
    1. Open the Lightsail console and navigate to the OpenClaw instance
    2. Go to the "Getting started" tab
    3. Run the provided CloudShell script to configure IAM access for Bedrock
    4. Access the dashboard at ${module.openclaw.dashboard_url}
    5. Use SSH (port 22) for browser pairing setup
  EOT
}
