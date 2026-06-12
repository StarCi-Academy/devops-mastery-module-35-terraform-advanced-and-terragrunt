# main.tf (network layer) — the LOWER layer. It "provisions" a network fabric
# using local/random resources (no cloud) and exposes a stable set of outputs
# that upper layers consume read-only via terraform_remote_state.
#
# Mapping to a real cloud: random_id.vpc == aws_vpc.this.id,
# random_id.subnet[*] == aws_subnet.private[*].id. The composition mechanics
# (separate state + outputs as contract) are identical.

# Stable-ish identifier for the VPC. keepers = re-generate only when env changes,
# mirroring how a real vpc id is stable across applies unless replaced.
resource "random_id" "vpc" {
  byte_length = 5
  keepers = {
    environment = var.environment
  }
}

# One id per private subnet — count drives blast-radius demos in the app layer.
resource "random_id" "subnet" {
  count       = var.subnet_count
  byte_length = 4
  keepers = {
    environment = var.environment
  }
}

# A local manifest file stands in for the real network resources existing on a
# cloud. It is the observable artifact that proves `apply` actually ran and that
# THIS state owns the network resources (and not the app state).
resource "local_file" "network_manifest" {
  filename = "${path.module}/network.manifest.json"
  content = jsonencode({
    environment = var.environment
    vpc_id      = "vpc-${random_id.vpc.hex}"
    vpc_cidr    = "${var.cidr_prefix}.0.0/16"
    subnet_ids  = [for s in random_id.subnet : "subnet-${s.hex}"]
  })
}
