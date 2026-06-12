package main

# Conftest/OPA policy that scans the Terraform plan JSON (terraform show -json).
# Rule: every module sourced from the public Registry MUST pin a version
# constraint, because module versions are NOT recorded in .terraform.lock.hcl.
# An unpinned registry module silently drifts on the next `init -upgrade`.

# Registry module addresses look like "namespace/name/provider" (two slashes,
# no scheme, no leading "./"). Local (./...) and git (git::...) sources are out
# of scope for this rule.
is_registry_source(src) {
    not startswith(src, "./")
    not startswith(src, "../")
    not contains(src, "::")
    count(split(src, "/")) == 3
}

deny[msg] {
    mod := input.configuration.root_module.module_calls[name]
    is_registry_source(mod.source)
    not mod.version_constraint
    msg := sprintf("module %q uses registry source %q without a pinned version", [name, mod.source])
}
