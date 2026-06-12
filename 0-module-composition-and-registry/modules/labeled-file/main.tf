terraform {
  required_providers {
    random = {
      source = "hashicorp/random"
    }
    local = {
      source = "hashicorp/local"
    }
  }
}

# A globally-unique suffix so two students never collide on the artifact name.
resource "random_id" "suffix" {
  byte_length = 4
}

locals {
  artifact_name = "${var.name_prefix}-${random_id.suffix.hex}"
}

# The child module's only side effect: write one labeled file on disk.
# No cloud, no credentials — the whole module is offline.
resource "local_file" "artifact" {
  filename = "${path.root}/out/${local.artifact_name}.json"
  content = jsonencode({
    name = local.artifact_name
    tags = var.tags
  })
}
