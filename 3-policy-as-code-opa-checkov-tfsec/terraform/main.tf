# terraform/main.tf
# Offline apply path: local + random providers only. No cloud, no credentials.
# `terraform apply` here writes real files on disk and a real terraform.tfstate,
# which drives the plan-JSON policy, state, import, moved and drift demos.

# A random suffix stands in for a "cloud resource id" so the manifest is unique
# per run, mirroring how a real bucket name would be globally unique.
resource "random_pet" "bucket_name" {
  length    = 2
  separator = "-"
}

# local_file is our stand-in "resource". Its JSON content is a manifest that the
# Rego policy inspects on the plan JSON exactly like it would inspect an
# aws_s3_bucket's tags — same `input.resource_changes[_]` traversal, no cloud.
resource "local_file" "bucket_manifest" {
  filename = "${path.module}/out/bucket-manifest.json"

  content = jsonencode({
    name        = random_pet.bucket_name.id
    acl         = var.acl
    encryption  = var.encryption_algorithm
    cost_center = var.cost_center
    environment = var.environment
  })
}
