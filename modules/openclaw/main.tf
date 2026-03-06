module "this" {
  source  = "cloudposse/label/null"
  version = "0.25.0"
  context = var.context
}

resource "random_password" "gateway_token" {
  length  = 32
  special = false
}

resource "aws_lightsail_instance" "openclaw" {
  name              = module.this.id
  availability_zone = var.availability_zone
  blueprint_id      = var.blueprint_id
  bundle_id         = var.bundle_id

  user_data = <<-EOF
    #!/bin/bash
    exec > /var/log/tailscale-setup.log 2>&1
    set -x

    echo "=== Tailscale setup starting at $(date) ==="

    # Wait for network connectivity (OpenClaw services may still be starting)
    echo "Waiting for network..."
    for i in $(seq 1 30); do
      if curl -sf --max-time 5 https://pkgs.tailscale.com > /dev/null 2>&1; then
        echo "Network ready after $i attempts"
        break
      fi
      sleep 5
    done

    # Install Tailscale
    echo "Installing Tailscale..."
    curl -fsSL https://tailscale.com/install.sh | sh

    # Enable and start the Tailscale daemon
    systemctl enable --now tailscaled
    sleep 5

    # Open OS-level firewall for Tailscale if UFW is active
    if command -v ufw > /dev/null 2>&1; then
      echo "Configuring UFW for Tailscale..."
      ufw allow in on tailscale0
      ufw allow 41641/udp  # Tailscale direct WireGuard port
    fi

    # Open OS-level firewall for Tailscale if iptables is managing rules
    if command -v iptables > /dev/null 2>&1; then
      echo "Adding iptables rules for Tailscale..."
      iptables -I INPUT -i tailscale0 -j ACCEPT
      iptables -I INPUT -p udp --dport 41641 -j ACCEPT
    fi

    # Join the tailnet
    # --ssh: enables Tailscale SSH (no key management)
    # --accept-routes: allows accessing other tailnet routes
    echo "Connecting to tailnet..."
    tailscale up --authkey=${var.tailscale_auth_key} --hostname=${module.this.id} --ssh --accept-routes

    echo "=== Tailscale setup complete at $(date) ==="
    tailscale status

    # --- Configure OpenClaw gateway for Tailscale Serve auth ---
    echo "Configuring OpenClaw gateway for Tailscale Serve..."

    # Wait for openclaw.json to exist (blueprint may still be setting up)
    for i in $(seq 1 30); do
      if [ -f /home/ubuntu/.openclaw/openclaw.json ]; then
        echo "openclaw.json found after $i attempts"
        break
      fi
      sleep 5
    done

    # Configure gateway for Tailscale Serve:
    # - auth.token: set to Terraform-generated token (known at plan time)
    # - auth.allowTailscale: accept Tailscale identity headers for connection auth
    # - controlUi.dangerouslyDisableDeviceAuth: skip device identity checks
    #   (safe because Tailscale provides network-level auth; token still required)
    python3 -c "
import json, sys
cfg_path = '/home/ubuntu/.openclaw/openclaw.json'
try:
    with open(cfg_path) as f:
        cfg = json.load(f)
    gw = cfg.setdefault('gateway', {})
    auth = gw.setdefault('auth', {})
    auth['token'] = '${random_password.gateway_token.result}'
    auth['allowTailscale'] = True
    gw.setdefault('controlUi', {})['dangerouslyDisableDeviceAuth'] = True
    with open(cfg_path, 'w') as f:
        json.dump(cfg, f, indent=2)
    print('openclaw.json updated: token + allowTailscale + dangerouslyDisableDeviceAuth')
except Exception as e:
    print(f'WARNING: failed to update openclaw.json: {e}', file=sys.stderr)
"

    # Override the gateway service to expose via Tailscale Serve
    mkdir -p /etc/systemd/system/openclaw-gateway.service.d
    cat > /etc/systemd/system/openclaw-gateway.service.d/tailscale-serve.conf <<'DROPIN'
[Service]
ExecStart=
ExecStart=/usr/bin/openclaw gateway --allow-unconfigured --tailscale serve
DROPIN

    systemctl daemon-reload

    # Restart gateway if already running; otherwise changes apply on next start
    if systemctl is-active --quiet openclaw-gateway; then
      systemctl restart openclaw-gateway
      echo "Gateway restarted with --tailscale serve"
    else
      echo "Gateway not yet running; --tailscale serve will activate on next start"
    fi

    echo "=== OpenClaw gateway configured for Tailscale Serve at $(date) ==="
  EOF

  tags = module.this.tags
}

# Lightsail instances return from the API before reaching "running" state.
# The static IP attachment and port config both require a running instance.
resource "time_sleep" "wait_for_instance" {
  depends_on      = [aws_lightsail_instance.openclaw]
  create_duration = "60s"
}

resource "aws_lightsail_static_ip" "openclaw" {
  name = "${module.this.id}-ip"
}

resource "aws_lightsail_static_ip_attachment" "openclaw" {
  static_ip_name = aws_lightsail_static_ip.openclaw.name
  instance_name  = aws_lightsail_instance.openclaw.name
  depends_on     = [time_sleep.wait_for_instance]
}

# Block all public access. Only Tailscale VPN is used for connectivity.
# Tailscale traffic flows through the WireGuard tunnel (tailscale0 interface),
# bypassing the Lightsail firewall entirely. This rule keeps SSH restricted
# to the Tailscale CGNAT range (100.64.0.0/10) which is unreachable from
# the public internet. At least one port_info block is required by the provider.
resource "aws_lightsail_instance_public_ports" "openclaw" {
  instance_name = aws_lightsail_instance.openclaw.name
  depends_on    = [time_sleep.wait_for_instance]

  port_info {
    protocol  = "tcp"
    from_port = 22
    to_port   = 22
    cidrs     = ["100.64.0.0/10"]
  }
}

# Verify Tailscale connected to the tailnet before marking apply as complete.
# Uses `tailscale ping` which leverages MagicDNS to find the instance by hostname.
# Requires the operator's machine to be on the same tailnet with Tailscale running.
resource "null_resource" "wait_for_tailscale" {
  depends_on = [
    aws_lightsail_instance.openclaw,
    aws_lightsail_static_ip_attachment.openclaw,
  ]

  provisioner "local-exec" {
    command = <<-SCRIPT
      echo "Waiting for '${module.this.id}' to appear on the tailnet..."

      # Pre-check: local Tailscale must be running
      if ! tailscale status > /dev/null 2>&1; then
        echo "WARNING: Local Tailscale is not running. Skipping tailnet verification."
        echo "Start Tailscale locally and run 'tailscale ping ${module.this.id}' to verify."
        exit 0
      fi

      for i in $(seq 1 30); do
        if tailscale ping --timeout=5s ${module.this.id} > /dev/null 2>&1; then
          echo "SUCCESS: ${module.this.id} is reachable on the tailnet"
          tailscale status | grep -i '${module.this.id}' || true
          exit 0
        fi
        echo "  Attempt $i/30 — not yet reachable, waiting 10s..."
        sleep 10
      done
      echo "TIMEOUT: ${module.this.id} did not become reachable within 5 minutes."
      echo "Check /var/log/tailscale-setup.log on the instance."
      exit 1
    SCRIPT
  }
}
