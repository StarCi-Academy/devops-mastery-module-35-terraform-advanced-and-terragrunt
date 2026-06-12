# scan-target.tf — a deliberately mis-configured S3 bucket used ONLY as a static
# scan target for checkov + tfsec. It is NEVER applied (no provider creds, no init);
# the scanners parse the HCL offline and report findings. This demonstrates
# policy-as-code on real Terraform without touching any cloud.

resource "aws_s3_bucket" "state_demo" {
  bucket = "starci-terragrunt-state-demo"
}

# Intentionally NOT encrypted and NOT versioned so tfsec/checkov raise findings,
# which the lesson then shows how to read and fix.
resource "aws_s3_bucket_public_access_block" "state_demo" {
  bucket                  = aws_s3_bucket.state_demo.id
  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}
