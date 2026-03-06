module "label" {
  source  = "cloudposse/label/null"
  version = "0.25.0"

  namespace   = var.namespace
  environment = var.environment
  name        = var.name
}

module "openclaw" {
  source = "./modules/openclaw"

  context            = module.label.context
  availability_zone  = var.availability_zone
  bundle_id          = var.bundle_id
  tailscale_auth_key = var.tailscale_auth_key
}
