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

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

resource "aws_s3_bucket_acl" "facturas" {
  bucket = aws_s3_bucket.facturas.id

  acl = "public-read"

  depends_on = [
    aws_s3_bucket_ownership_controls.facturas,
    aws_s3_bucket_public_access_block.facturas,
  ]
}
