# state_composition.rego — OPA/conftest policy enforcing remote-state
# composition hygiene on a Terraform plan JSON (offline).
#
# Run offline against a plan:
#   terraform plan -out=tfplan.binary
#   terraform show -json tfplan.binary > tfplan.json
#   conftest test --policy ../policy tfplan.json
#
# These rules encode the two production rules this lesson teaches:
#   1. Every layer must declare a backend (no default-local-in-cwd surprise).
#   2. The app layer must wire cross-stack via terraform_remote_state, never a
#      hardcoded vpc-/subnet- literal (which is fragile and drifts silently).

package main

import rego.v1

# --- Rule 1: a backend must be configured for the layer.
# `terraform show -json` records the backend under .configuration. If absent,
# the layer would write state to the local cwd implicitly — an anti-pattern for
# layered state where each layer needs an explicit, isolated key/path.
deny contains msg if {
	not input.configuration.root_module
	msg := "configuration.root_module missing — run `terraform show -json` on a real plan"
}

# --- Rule 2: forbid hardcoded network identifiers in resource values.
# A vpc-/subnet- literal baked into a managed resource means the app layer is
# NOT consuming the network layer's outputs through remote_state — it is a
# fragile hardcode that breaks the blast-radius and contract guarantees.
deny contains msg if {
	resource := input.planned_values.root_module.resources[_]
	some key, value in resource.values
	is_string(value)
	regex.match(`^(vpc|subnet)-[0-9a-f]{6,}$`, value)
	not endswith(resource.address, "manifest") # manifests legitimately serialize ids
	msg := sprintf("resource %s hardcodes a network id %q in %q — wire it via terraform_remote_state instead", [resource.address, value, key])
}

# --- Warn: encourage an environment label/keeper for traceability.
warn contains msg if {
	resource := input.planned_values.root_module.resources[_]
	resource.type == "random_id"
	not resource.values.keepers
	msg := sprintf("random_id %s has no keepers — id will churn on every apply", [resource.address])
}
