# policy/terraform.rego — OPA / conftest policy gate for the Terraform plan.
# Rego v1 syntax (OPA 1.x / conftest). Run offline against a plan JSON:
#   terraform plan -out=tfplan.binary
#   terraform show -json tfplan.binary > tfplan.json
#   conftest test --policy policy tfplan.json
#
# Two production guardrails this lesson cares about:
#  1. A plan must never silently DESTROY or RECREATE a stateful resource during a
#     refactor — that is the moved {} failure mode (rename without moved).
#  2. No cloud provider must sneak into the offline lab tier.
package main

import rego.v1

# Reject a pure delete (resource removed from config without a moved {}).
deny contains msg if {
	rc := input.resource_changes[_]
	rc.change.actions == ["delete"]
	msg := sprintf("blocked: plan destroys %q - use a moved {} block to refactor without destroy", [rc.address])
}

# Reject delete-then-create (recreate) on any address.
deny contains msg if {
	rc := input.resource_changes[_]
	rc.change.actions == ["delete", "create"]
	msg := sprintf("blocked: plan recreates %q (destroy+create) - verify this is intentional, not a missing moved {}", [rc.address])
}

# Keep the offline tier offline: no aws/google/azurerm resources allowed.
deny contains msg if {
	rc := input.resource_changes[_]
	forbidden := {"registry.terraform.io/hashicorp/aws", "registry.terraform.io/hashicorp/google", "registry.terraform.io/hashicorp/azurerm"}
	forbidden[rc.provider_name]
	msg := sprintf("blocked: %q uses cloud provider %q - offline lab tier must use random/local only", [rc.address, rc.provider_name])
}
