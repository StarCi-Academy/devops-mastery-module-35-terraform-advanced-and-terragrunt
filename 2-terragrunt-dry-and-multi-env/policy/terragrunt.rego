package main

# conftest policy run OFFLINE against `terraform show -json` plan output.
# It guards against the classic Terragrunt mock_outputs leak: a synthetic
# "vpc-mock-" value reaching an apply because mock_outputs_allowed_terraform_commands
# was set too permissively. The rule walks every planned resource value and denies
# if any string carries the mock marker.

import rego.v1

# Deny when any planned resource value embeds a mock VPC id (mock leaked into apply).
deny contains msg if {
	rc := input.resource_changes[_]
	some value in resource_strings(rc.change.after)
	contains(value, "vpc-mock-")
	msg := sprintf("%s embeds a mock VPC id — mock_outputs leaked into apply (set mock_outputs_allowed_terraform_commands = [\"validate\", \"plan\"])", [rc.address])
}

# resource_strings flattens every leaf string inside a resource's "after" values,
# recursing through nested objects (keepers) and the jsonencoded content field.
resource_strings(obj) := strings if {
	strings := {s |
		walk(obj, [_, leaf])
		is_string(leaf)
		s := leaf
	}
}
