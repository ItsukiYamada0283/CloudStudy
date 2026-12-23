output "bucket_name" {
  description = "研修資料の保管先としてアプリが参照するバケット名"
  value       = aws_s3_bucket.handouts.id
}
