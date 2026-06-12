package main

# tags.rego
# Org-specific tag compliance, enforced offline on the plan JSON. Every manifest
# must carry a non-empty CostCenter and an Environment in the allowed enum.

allowed_environments := {"dev", "staging", "prod"}

tag_manifests[obj] {
	rc := input.resource_changes[_]
	rc.type == "local_file"
	obj := json.unmarshal(rc.change.after.content)
}

# Deny a missing or empty CostCenter tag.
deny[msg] {
	m := tag_manifests[_]
	not has_cost_center(m)
	msg := sprintf("Resource '%s' must carry a non-empty CostCenter tag", [m.name])
}

# Deny an Environment outside the allowed enum.
deny[msg] {
	m := tag_manifests[_]
	not allowed_environments[m.environment]
	msg := sprintf("Resource '%s' has Environment '%s' outside {dev,staging,prod}", [m.name, m.environment])
}

has_cost_center(m) {
	m.cost_center != ""
}
