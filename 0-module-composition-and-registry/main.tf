# A public Terraform Registry module. cloudposse/label/null is a pure-null
# label generator (50M+ downloads, no cloud provider, no credentials) — so
# `terraform init` resolves it from the Registry over plain HTTPS and `apply`
# touches no cloud. It demonstrates registry composition + version pinning
# without spending a cent.
module "label" {
  source  = "cloudposse/label/null"
  version = "~> 0.25"

  namespace   = "starci"
  environment = var.environment
  name        = var.lesson_slug

  tags = {
    ManagedBy = "Terraform"
    Lesson    = var.lesson_slug
  }
}

# A local child module composed via output -> input chaining: the label
# module's computed id and tags flow in as this module's inputs. This is the
# core composition pattern — modules never reference each other directly, only
# through the root wiring explicit inputs/outputs.
module "artifact" {
  source = "./modules/labeled-file"

  name_prefix = "lesson-${module.label.id}"
  tags        = module.label.tags
}
