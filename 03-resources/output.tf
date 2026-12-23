output "vpc_id" {
  description = "ID of the existing VPC selected for the lesson."
  value       = data.aws_vpc.selected.id
}

output "private_subnet_ids" {
  description = "IDs of private subnets selected for the lesson."
  value       = data.aws_subnets.private.ids
}

output "s3_bucket_name" {
  description = "Name of the lesson S3 bucket."
  value       = aws_s3_bucket.demo.id
}

output "ec2_instance_id" {
  description = "ID of the EC2 resource lesson instance."
  value       = aws_instance.developer_instance.id
}

output "efs_file_system_id" {
  description = "ID of the EFS resource lesson file system."
  value       = aws_efs_file_system.example.id
}