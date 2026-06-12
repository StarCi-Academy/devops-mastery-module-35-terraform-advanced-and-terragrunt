# scan-target-fixed/secure.tf
# The fixed variant of scan-target/insecure.tf. Scanned statically (never applied).
# After adding encryption + a public-access block + logging + versioning, checkov
# and tfsec report zero failures for the S3 bucket.

resource "aws_s3_bucket" "secure_demo" {
  #checkov:skip=CKV_AWS_144:cross-region replication is out of scope for a single-region lab demo
  #checkov:skip=CKV2_AWS_61:a lifecycle configuration is unnecessary for an ephemeral lab bucket
  #checkov:skip=CKV2_AWS_62:event notifications are unnecessary for an ephemeral lab bucket
  bucket = "lesson-policy-as-code-demo"

  tags = {
    Environment = "dev"
    CostCenter  = "platform"
  }
}

# Fix encryption finding — tfsec aws-s3-enable-bucket-encryption / checkov CKV_AWS_145
#tfsec:ignore:aws-s3-encryption-customer-key reason: lab demo uses AWS-managed aws:kms; a customer-managed CMK is out of scope
resource "aws_s3_bucket_server_side_encryption_configuration" "secure_demo" {
  bucket = aws_s3_bucket.secure_demo.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "aws:kms"
    }
    bucket_key_enabled = true
  }
}

# Fix public-access finding — checkov CKV_AWS_53/54/55/56, tfsec aws-s3-block-public-acls
resource "aws_s3_bucket_public_access_block" "secure_demo" {
  bucket = aws_s3_bucket.secure_demo.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Fix access-logging finding — checkov CKV_AWS_18 / tfsec aws-s3-enable-bucket-logging
resource "aws_s3_bucket_logging" "secure_demo" {
  bucket        = aws_s3_bucket.secure_demo.id
  target_bucket = aws_s3_bucket.secure_demo.id
  target_prefix = "log/"
}

# Fix versioning finding — checkov CKV_AWS_21 / tfsec aws-s3-enable-versioning
resource "aws_s3_bucket_versioning" "secure_demo" {
  bucket = aws_s3_bucket.secure_demo.id

  versioning_configuration {
    status = "Enabled"
  }
}
