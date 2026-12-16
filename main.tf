locals {
  resource_prefix = "${var.app_name}-${var.environment}"
}

resource "terraform_data" "metadata" {
  input = {
    prefix     = local.resource_prefix
    managed_by = "terraform"
  }
}
