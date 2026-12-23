# Existing AWS resource lesson. The data sources discover a tagged VPC and
# private subnets instead of requiring account-specific IDs in this example.
data "aws_vpc" "selected" {
  filter {
    name   = "tag:Name"
    values = [var.vpc_name]
  }
}

data "aws_subnets" "private" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.selected.id]
  }

  tags = var.private_subnet_tags
}

data "aws_subnet" "private" {
  id = data.aws_subnets.private.ids[0]
}

data "aws_ami" "amazon_linux_2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "root-device-type"
    values = ["ebs"]
  }
}

locals {
  developer_group_name = try(
    one([for group in aws_iam_group.developers : group.name if group.name == var.developer_group]),
    null
  )
}

resource "aws_s3_bucket" "demo" {
  bucket = var.bucket_name

  tags = {
    Name = var.bucket_name
  }
}

resource "aws_s3_bucket_public_access_block" "demo" {
  bucket = aws_s3_bucket.demo.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_ownership_controls" "demo" {
  bucket = aws_s3_bucket.demo.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_versioning" "demo" {
  bucket = aws_s3_bucket.demo.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "demo" {
  bucket = aws_s3_bucket.demo.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_iam_user" "developer" {
  for_each = toset(var.user_name)
  name     = each.value
}

resource "aws_iam_group" "developers" {
  for_each = toset(var.group_name)
  name     = each.value
}

resource "aws_iam_group_membership" "developers_membership" {
  for_each = {
    for group_name in var.group_name :
    group_name => group_name
  }

  name  = "${each.key}-membership"
  group = aws_iam_group.developers[each.key].name
  users = lookup(var.group_memberships, each.key, [])
}

resource "aws_iam_policy" "developers_policy" {
  name        = var.policy_name
  description = "Read-only access to the lesson S3 bucket"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "ListLessonBucket"
        Effect   = "Allow"
        Action   = ["s3:ListBucket"]
        Resource = [aws_s3_bucket.demo.arn]
      },
      {
        Sid      = "ReadLessonObjects"
        Effect   = "Allow"
        Action   = ["s3:GetObject"]
        Resource = ["${aws_s3_bucket.demo.arn}/*"]
      }
    ]
  })
}

resource "aws_iam_group_policy_attachment" "developers_policy" {
  count = local.developer_group_name != null ? 1 : 0

  group      = local.developer_group_name
  policy_arn = aws_iam_policy.developers_policy.arn
}

resource "aws_iam_role" "developer_role" {
  name = "developer-s3-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "lambda.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_policy" "developers_s3_policy" {
  name        = "developers-s3-policy"
  description = "Read-only access to the lesson S3 bucket"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["s3:ListBucket"]
        Resource = [aws_s3_bucket.demo.arn]
      },
      {
        Effect   = "Allow"
        Action   = ["s3:GetObject"]
        Resource = ["${aws_s3_bucket.demo.arn}/*"]
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "developer_s3_policy_attachment" {
  role       = aws_iam_role.developer_role.name
  policy_arn = aws_iam_policy.developers_s3_policy.arn
}

resource "aws_iam_role" "developer_ec2_role" {
  name = "developer-ec2-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_instance_profile" "developer_profile" {
  name = "developer-profile"
  role = aws_iam_role.developer_ec2_role.name
}

resource "aws_security_group" "developer_ec2" {
  name_prefix = "developer-ec2-"
  description = "Security group for the EC2 resource lesson"
  vpc_id      = data.aws_vpc.selected.id

  egress {
    description = "Outbound IPv4"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "developer-ec2"
  }
}

resource "aws_instance" "developer_instance" {
  ami                  = data.aws_ami.amazon_linux_2023.id
  instance_type        = "t3.micro"
  subnet_id            = data.aws_subnets.private.ids[0]
  iam_instance_profile = aws_iam_instance_profile.developer_profile.name
  vpc_security_group_ids = [
    aws_security_group.developer_ec2.id
  ]

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }

  root_block_device {
    encrypted   = true
    volume_type = "gp3"
  }
}

resource "aws_ebs_volume" "example" {
  size              = var.ebs_volume_size
  type              = var.ebs_volume_type
  availability_zone = data.aws_subnet.private.availability_zone
  encrypted         = var.ebs_encrypted

  tags = {
    Name = "zero-to-infra-example"
  }
}

resource "aws_efs_file_system" "example" {
  creation_token = "zero-to-infra-shared-storage-${var.environment}"
  encrypted      = true

  tags = {
    Name = "zero-to-infra-shared-storage"
  }
}

resource "aws_security_group" "efs" {
  name_prefix = "efs-"
  description = "Allow NFS from the EC2 lesson security group"
  vpc_id      = data.aws_vpc.selected.id

  ingress {
    description     = "NFS from EC2 lesson instances"
    from_port       = 2049
    to_port         = 2049
    protocol        = "tcp"
    security_groups = [aws_security_group.developer_ec2.id]
  }

  tags = {
    Name = "efs"
  }
}

resource "aws_efs_mount_target" "example" {
  count = length(data.aws_subnets.private.ids)

  file_system_id  = aws_efs_file_system.example.id
  subnet_id       = data.aws_subnets.private.ids[count.index]
  security_groups = [aws_security_group.efs.id]
}
