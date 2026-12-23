# Production-oriented AWS VPC example

This standalone Terraform root creates a multi-AZ VPC with public, private,
and isolated subnets, route tables, NAT gateways, NACLs, VPC Flow Logs,
S3/DynamoDB gateway endpoints, and configurable interface endpoints.

This is an infrastructure example, not an automatically deployable application:
AWS account permissions, region capacity, CIDR ownership, and organizational
network policy still need to be reviewed.

## Design

- Three AZs by default, configurable from two to six.
- `/24` public, private, and isolated subnets derived from the VPC CIDR.
- Public subnets route to an Internet Gateway.
- Private subnets route to NAT gateways.
- Isolated subnets have no default internet route.
- S3 and DynamoDB gateway endpoints are attached to all route tables.
- Interface endpoints can be enabled for selected AWS services.
- VPC Flow Logs are delivered to CloudWatch Logs.

## Run

```sh
cd 11-production-vpc
terraform init
terraform fmt -check
terraform validate
terraform plan
```

Only run `terraform apply` after confirming the AWS account, region, CIDRs,
AZ availability, endpoint services, NAT cost/availability choice, and tags.

Example overrides can be passed on the CLI:

```sh
terraform plan \
  -var='aws_region=us-east-1' \
  -var='environment=production' \
  -var='vpc_cidr=10.100.0.0/16' \
  -var='nat_gateway_per_az=true'
```

## Remote state

Copy `backend.tf.example` to `backend.tf`, replace placeholders, and ensure
the S3 bucket, KMS key, and DynamoDB lock table already exist. Then run
`terraform init -reconfigure`.

Do not store credentials in Terraform variables or source files. Use an AWS
CLI profile, IAM role, workload identity, or another approved credential
provider.

## Production review checklist

- Confirm the VPC CIDR does not overlap peered, on-premises, or Transit
  Gateway networks.
- Confirm the requested AZs and NAT gateway pattern are approved.
- Review NACL and security-group policy for each workload tier.
- Decide whether CloudWatch Flow Log retention meets policy.
- Enable endpoints only for services required by workloads.
- Define workload security groups and private DNS usage outside this root.
- Configure monitoring, alarms, AWS Organizations/SCPs, backups, and
  account-level controls separately.
