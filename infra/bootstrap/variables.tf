variable "aws_region" {
  description = "AWS region for the Terraform remote state bucket."
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Project prefix used for resource naming."
  type        = string
  default     = "nick-faircloth-portfolio"
}

variable "state_bucket_name" {
  description = "Optional explicit S3 bucket name for Terraform state. Leave empty to auto-generate with AWS account ID."
  type        = string
  default     = ""
}
