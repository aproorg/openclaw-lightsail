resource "aws_lightsail_instance" "openclaw" {
  name              = var.instance_name
  availability_zone = var.availability_zone
  blueprint_id      = var.blueprint_id
  bundle_id         = var.bundle_id

  tags = var.tags
}

# Lightsail instances return from the API before reaching "running" state.
# The static IP attachment and port config both require a running instance.
resource "time_sleep" "wait_for_instance" {
  depends_on      = [aws_lightsail_instance.openclaw]
  create_duration = "60s"
}

resource "aws_lightsail_static_ip" "openclaw" {
  name = "${var.instance_name}-ip"
}

resource "aws_lightsail_static_ip_attachment" "openclaw" {
  static_ip_name = aws_lightsail_static_ip.openclaw.name
  instance_name  = aws_lightsail_instance.openclaw.name
  depends_on     = [time_sleep.wait_for_instance]
}

resource "aws_lightsail_instance_public_ports" "openclaw" {
  instance_name = aws_lightsail_instance.openclaw.name
  depends_on    = [time_sleep.wait_for_instance]

  port_info {
    protocol  = "tcp"
    from_port = 22
    to_port   = 22
  }

  port_info {
    protocol  = "tcp"
    from_port = 80
    to_port   = 80
  }

  port_info {
    protocol  = "tcp"
    from_port = 443
    to_port   = 443
  }
}
