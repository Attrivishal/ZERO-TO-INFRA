provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = "zero-to-infra"
      Environment = var.environment
      ManagedBy   = "Terraform"
    }
  }
}