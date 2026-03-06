output "id" {
  description = "CloudPosse label ID (used for all resource names)"
  value       = module.openclaw.id
}

output "instance_name" {
  description = "Name of the OpenClaw Lightsail instance"
  value       = module.openclaw.instance_name
}

output "static_ip" {
  description = "Static IP (public ports blocked — use Tailscale)"
  value       = module.openclaw.static_ip
}

output "instance_arn" {
  description = "ARN of the Lightsail instance"
  value       = module.openclaw.instance_arn
}

output "gateway_token" {
  description = "Gateway token — enter once in the Control UI Overview tab on first access"
  value       = module.openclaw.gateway_token
  sensitive   = true
}

output "dashboard_url" {
  description = "OpenClaw dashboard URL (via Tailscale)"
  value       = module.openclaw.dashboard_url
}

output "post_deploy_instructions" {
  description = "Steps to complete after Terraform apply"
  value       = <<-EOT
    Post-deploy steps:
    1. Verify the instance appears on your tailnet: https://login.tailscale.com/admin/machines
    2. Open the dashboard: https://${module.openclaw.id}.<tailnet>.ts.net
    3. First time only: go to Overview tab, paste the gateway token, click Connect
       Get the token: terraform output -raw gateway_token
    4. Configure Bedrock IAM: Lightsail console → instance → Getting started tab → run CloudShell script
    5. All access is through Tailscale VPN — no public ports are open
  EOT
}
