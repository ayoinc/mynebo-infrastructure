resource "aws_s3_bucket" "deployments" {
  bucket = "${var.project_name}-deployments-${var.random_suffix}"
}

resource "aws_s3_bucket_versioning" "deployments" {
  bucket = aws_s3_bucket.deployments.id
  versioning_configuration {
    status = "Enabled"
  }
}