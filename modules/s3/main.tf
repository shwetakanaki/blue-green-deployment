resource "aws_s3_bucket" "artifact" {
  bucket = var.artifact_bucket_name
}
output "bucket_name" { value = aws_s3_bucket.artifact.id }
