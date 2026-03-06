output "id" {
  description = "CloudPosse label ID used for resource naming"
  value       = module.this.id
}

output "instance_name" {
  description = "Name of the Lightsail instance"
  value       = aws_lightsail_instance.openclaw.name
}

output "static_ip" {
  description = "Static IP address (public ports are blocked — use Tailscale to connect)"
  value       = aws_lightsail_static_ip.openclaw.ip_address
}

output "instance_arn" {
  description = "ARN of the Lightsail instance"
  value       = aws_lightsail_instance.openclaw.arn
}

output "gateway_token" {
  description = "Gateway token for the Control UI (enter once in Overview tab on first access)"
  value       = random_password.gateway_token.result
  sensitive   = true
}

output "dashboard_url" {
  description = "Access the dashboard via Tailscale Serve (HTTPS with valid cert). The tailnet suffix varies per account — run `tailscale serve status` on the instance for the exact URL."
  value       = "https://${module.this.id}.<tailnet>.ts.net (run: tailscale serve status)"
}
