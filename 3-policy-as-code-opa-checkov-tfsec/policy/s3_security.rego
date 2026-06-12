package main

# s3_security.rego
# Runs offline on `terraform show -json` of the local/random plan. The local_file
# "bucket_manifest" carries the same fields a real aws_s3_bucket would expose
# (acl, encryption), so the deny logic is identical to a cloud policy — we just
# read them out of the manifest JSON instead of an aws provider attribute.

# Decode the manifest content of every local_file resource in the plan.
manifests[obj] {
	rc := input.resource_changes[_]
	rc.type == "local_file"
	obj := json.unmarshal(rc.change.after.content)
}

# Deny a public-read ACL.
deny[msg] {
	m := manifests[_]
	m.acl == "public-read"
	msg := sprintf("S3 bucket '%s' must not have a public-read ACL", [m.name])
}

# Deny a manifest with encryption disabled (empty algorithm).
deny[msg] {
	m := manifests[_]
	m.encryption == ""
	msg := sprintf("S3 bucket '%s' must have encryption enabled", [m.name])
}
