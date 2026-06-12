# main.tf (app layer) — reads the network layer's outputs READ-ONLY through
# terraform_remote_state, then places a workload "into" the network's subnets.
# This is the heart of cross-stack composition.

# Cross-stack read. backend = "local" points at the network layer's state FILE.
# In production this is backend = "s3" with the network layer's `key`. Either
# way it is READ-ONLY: the app layer can see network OUTPUTS but cannot mutate
# any network resource — that is what bounds the blast radius.
data "terraform_remote_state" "network" {
  backend = "local"
  config = {
    path = var.network_state_path
  }
}

locals {
  # Resolve the contract from the lower layer. If the network layer has not been
  # applied yet, this state file does not exist and `terraform init` of the app
  # layer fails — proving apply ORDER matters (network first, app second).
  vpc_id     = data.terraform_remote_state.network.outputs.vpc_id
  subnet_ids = data.terraform_remote_state.network.outputs.private_subnet_ids
}

# The workload. It depends on the network output for placement but lives 100% in
# the APP state. random_id.app re-keys on instance_size so flipping the size is
# an in-place-style change isolated to this layer.
resource "random_id" "app" {
  byte_length = 4
  keepers = {
    instance_size = var.instance_size
  }
}

resource "local_file" "app_manifest" {
  filename = "${path.module}/app.manifest.json"
  content = jsonencode({
    instance_id   = "i-${random_id.app.hex}"
    instance_size = var.instance_size
    # Consumed cross-stack: placed into the FIRST subnet the network layer owns.
    placed_in_vpc    = local.vpc_id
    placed_in_subnet = local.subnet_ids[0]
  })
}
