resource "aws_s3_bucket" "artifacts" {
  bucket = var.s3_bucket_name

  tags = merge(
    var.common_tags,
    {
      Name = "Application Artifacts"
    }
  )
}