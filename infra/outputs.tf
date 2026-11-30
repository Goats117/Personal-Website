output "site_bucket_name" {
  description = "Private S3 bucket holding static website assets."
  value       = aws_s3_bucket.site.bucket
}

output "cloudfront_distribution_id" {
  description = "CloudFront distribution ID for cache invalidation."
  value       = aws_cloudfront_distribution.site.id
}

output "cloudfront_domain_name" {
  description = "Default CloudFront domain name."
  value       = aws_cloudfront_distribution.site.domain_name
}

output "website_url" {
  description = "Live HTTPS URL for the portfolio."
  value       = var.custom_domain != "" ? "https://${var.custom_domain}" : "https://${aws_cloudfront_distribution.site.domain_name}"
}

output "github_actions_role_arn" {
  description = "IAM Role ARN to configure in GitHub Actions (AWS_DEPLOY_ROLE_ARN)."
  value       = aws_iam_role.github_deploy.arn
}

output "github_drift_role_arn" {
  description = "Read-only IAM Role ARN for scheduled Terraform drift detection (AWS_DRIFT_ROLE_ARN)."
  value       = aws_iam_role.github_drift.arn
}
