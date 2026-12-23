variable "aws_region" {
  description = "AWS region in which to create resources."
  type        = string
  default     = "us-east-1"
}

variable "bucket_name" {
  description = "Globally unique S3 bucket name."
  type        = string

  validation {
    condition     = length(var.bucket_name) >= 3 && can(regex("^[a-z0-9][a-z0-9.-]*[a-z0-9]$", var.bucket_name))
    error_message = "bucket_name must use a valid lowercase S3 bucket name format."
  }
}

variable "user_name" {
  description = "IAM user names."
  type        = list(string)
  default     = []
}

variable "group_name" {
  description = "IAM group names."
  type        = list(string)
  default     = []
}

variable "policy_name" {
  description = "Name of the lesson IAM policy."
  type        = string
  default     = "developers-policy"
}

variable "developer_group" {
  description = "Group that receives the developers read-only S3 policy."
  type        = string
  default     = "developers"
}

variable "group_memberships" {
  description = "Map of IAM group names to user names that should belong to each group."
  type        = map(list(string))
  default     = {}
}

variable "ebs_volume_size" {
  description = "Size of the example EBS volume in GiB."
  type        = number
  default     = 20

  validation {
    condition     = var.ebs_volume_size >= 1
    error_message = "ebs_volume_size must be at least 1 GiB."
  }
}

variable "ebs_volume_type" {
  description = "EBS volume type."
  type        = string
  default     = "gp3"

  validation {
    condition     = contains(["gp2", "gp3", "io1", "io2", "st1", "sc1"], var.ebs_volume_type)
    error_message = "ebs_volume_type must be a supported AWS EBS volume type."
  }
}

variable "ebs_encrypted" {
  description = "Whether the example EBS volume should be encrypted."
  type        = bool
  default     = true
}

variable "vpc_name" {
  description = "Name tag of an existing VPC used by the lesson."
  type        = string

  validation {
    condition     = length(trimspace(var.vpc_name)) > 0
    error_message = "vpc_name must not be empty."
  }
}

variable "private_subnet_tags" {
  description = "Tags used to discover private subnets in the selected VPC."
  type        = map(string)

  validation {
    condition     = length(var.private_subnet_tags) > 0
    error_message = "private_subnet_tags must select at least one tag."
  }
}

variable "environment" {
  description = "Environment name."
  type        = string
  default     = "dev"

  validation {
    condition     = length(trimspace(var.environment)) > 0
    error_message = "environment must not be empty."
  }
}

