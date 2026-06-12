# scan-target/insecure.tf
# This file is NEVER applied. checkov and tfsec parse the HCL statically
# (their own parser, no `terraform init`, no AWS credentials, fully offline).
# It intentionally declares an insecure S3 bucket so the scanners report findings.

resource "aws_s3_bucket" "public_demo" {
  bucket = "lesson-policy-as-code-demo"

  tags = {
    Environment = "dev"
  }
}

# Public ACL — tfsec aws-s3-no-public-access-with-acl / checkov CKV_AWS_53
resource "aws_s3_bucket_acl" "public_demo" {
  bucket = aws_s3_bucket.public_demo.id
  acl    = "public-read"
}
