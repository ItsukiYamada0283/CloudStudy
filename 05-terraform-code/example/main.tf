resource "aws_s3_bucket" "handouts" {
  bucket_prefix = "cloudstudy-handouts-"
  force_destroy = false

  tags = {
    Project     = "CloudStudy"
    Environment = var.environment
  }
}

resource "aws_s3_bucket_public_access_block" "handouts" {
  bucket = aws_s3_bucket.handouts.id

  block_public_acls       = true
  ignore_public_acls      = true
  block_public_policy     = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "handouts" {
  bucket = aws_s3_bucket.handouts.id

  versioning_configuration {
    status = "Enabled"
  }
}
