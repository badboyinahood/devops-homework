output "bucket_name" {
  description = "Name of the S3 bucket"
  value       = aws_s3_bucket.terraform_state.id
}

output "bucket_url" {
  description = "S3 URL of the Terraform state bucket"
  value       = "s3://${aws_s3_bucket.terraform_state.id}"
}

output "dynamodb_table_name" {
  description = "Name of the DynamoDB locking table"
  value       = aws_dynamodb_table.terraform_locks.name
}
