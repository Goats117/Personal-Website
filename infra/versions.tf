terraform {
  required_version = ">= 1.10.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.80"
    }
  }

  # Remote state stored in S3 with native S3 lockfile (no DynamoDB table needed)
  # Pass bucket/key/region via `terraform init -backend-config=backend.hcl`
  backend "s3" {
    encrypt      = true
    use_lockfile = true
  }
}
