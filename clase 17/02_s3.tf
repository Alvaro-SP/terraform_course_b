resource "aws_s3_bucket" "facturas" {
  bucket        = "edutek-c17-facturas"
  force_destroy = true
}

resource "aws_s3_bucket_ownership_controls" "facturas" {
  bucket = aws_s3_bucket.facturas.id

  rule {
    object_ownership = "BucketOwnerPreferred"
  }
}

resource "aws_s3_bucket_public_access_block" "facturas" {
  bucket = aws_s3_bucket.facturas.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_acl" "facturas" {
  bucket = aws_s3_bucket.facturas.id

  acl = "private"

  depends_on = [
    aws_s3_bucket_ownership_controls.facturas,
    aws_s3_bucket_public_access_block.facturas,
  ]
}
