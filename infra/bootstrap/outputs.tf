output "tfstate_bucket_name" {
  description = "S3 bucket name for Terraform remote state."
  value       = aws_s3_bucket.tfstate.bucket
}

output "backend_config_example" {
  description = "Use these values in infra/backend.hcl or terraform init -backend-config."
  value       = "bucket = \"${aws_s3_bucket.tfstate.bucket}\"\nkey    = \"portfolio/terraform.tfstate\"\nregion = \"${var.aws_region}\""
}
