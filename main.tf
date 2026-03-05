module "openclaw" {
  source = "./modules/openclaw"

  instance_name     = var.instance_name
  availability_zone = var.availability_zone
  bundle_id         = var.bundle_id
  tags              = var.tags
}
