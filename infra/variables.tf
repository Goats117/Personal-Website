variable "aws_region" {
  description = "AWS region for S3 origin and IAM resources."
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Project prefix for resource naming and tags."
  type        = string
  default     = "nick-faircloth-portfolio"
}

variable "environment" {
  description = "Deployment environment label."
  type        = string
  default     = "prod"
}

variable "site_bucket_name" {
  description = "Optional explicit S3 bucket name for static site files. Leave empty to auto-generate."
  type        = string
  default     = ""
}

variable "price_class" {
  description = "CloudFront price class. PriceClass_100 (US/CA/EU) minimizes data transfer costs."
  type        = string
  default     = "PriceClass_100"
}

variable "custom_domain" {
  description = "Optional custom domain name (e.g., nickfaircloth.com). Leave empty to use the free CloudFront domain."
  type        = string
  default     = ""
}

variable "acm_certificate_arn" {
  description = "ACM certificate ARN in us-east-1 (required only when custom_domain is set)."
  type        = string
  default     = ""
}

variable "github_repo" {
  description = "GitHub repository in owner/repo format allowed to assume the OIDC deployment role."
  type        = string
  default     = "Goats117/Personal-Website"
}

variable "create_oidc_provider" {
  description = "Set to false if your AWS account already has the GitHub Actions OIDC provider configured."
  type        = bool
  default     = true
}

variable "existing_oidc_provider_arn" {
  description = "ARN of existing GitHub OIDC provider if create_oidc_provider is false."
  type        = string
  default     = ""
}

variable "tfstate_bucket_name" {
  description = "Optional S3 remote state bucket name (grants read-only drift role access to read state)."
  type        = string
  default     = ""
}
