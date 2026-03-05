output "instance_name" {
  description = "Name of the Lightsail instance"
  value       = aws_lightsail_instance.openclaw.name
}

output "static_ip" {
  description = "Static IP address for the OpenClaw dashboard"
  value       = aws_lightsail_static_ip.openclaw.ip_address
}

output "instance_arn" {
  description = "ARN of the Lightsail instance"
  value       = aws_lightsail_instance.openclaw.arn
}

output "dashboard_url" {
  description = "URL for the OpenClaw dashboard"
  value       = "https://${aws_lightsail_static_ip.openclaw.ip_address}"
}
