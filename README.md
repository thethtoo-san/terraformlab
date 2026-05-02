# Terraform AWS VPC Infrastructure

This Terraform project creates a basic AWS VPC infrastructure with public and private subnets, NAT gateway, and EC2 instances.

## Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                        VPC (10.0.0.0/16)                    │
│                                                             │
│  ┌─────────────────────────────────────────────────────┐    │
│  │                  Public Subnets                      │    │
│  │  ┌──────────────────┐    ┌──────────────────┐        │    │
│  │  │  public_sub1     │    │  public_sub2     │        │    │
│  │  │  10.0.1.0/24    │    │  10.0.2.0/24    │        │    │
│  │  │  (us-east-1a)   │    │  (us-east-1b)   │        │    │
│  │  │                  │    │                  │        │    │
│  │  │  ┌──────────┐   │    │  ┌──────────┐   │        │    │
│  │  │  │   app1   │   │    │  │   app2   │   │        │    │
│  │  │  └──────────┘   │    │  └──────────┘   │        │    │
│  │  └────────┬─────────┘    └────────┬─────────┘        │    │
│  └──────────┼───────────────────────┼──────────────────┘    │
│             │                       │                       │
│       ┌─────┴─────┐                 │                       │
│       │  NAT GW   │                 │                       │
│       └─────┬─────┘                 │                       │
│             │                       │                       │
│  ┌──────────┼───────────────────────┴───────────────────┐  │
│  │               Private Subnets                         │  │
│  │  ┌──────────────────┐    ┌──────────────────┐       │  │
│  │  │  private_sub1    │    │  private_sub2    │       │  │
│  │  │  10.0.3.0/24    │    │  10.0.4.0/24    │       │  │
│  │  │  (us-east-1a)   │    │  (us-east-1b)   │       │  │
│  │  │                  │    │                  │       │  │
│  │  │  ┌──────────┐   │    │  ┌──────────┐   │       │  │
│  │  │  │   db1    │   │    │  │   db2    │   │       │  │
│  │  │  └──────────┘   │    │  └──────────┘   │       │  │
│  │  └──────────────────┘    └──────────────────┘       │  │
│  └───────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────┘
```

## Resources Created

| Resource | Description |
|----------|-------------|
| `aws_vpc.main_vpc` | VPC with CIDR 10.0.0.0/16 |
| `aws_internet_gateway.main_igw` | Internet Gateway for public access |
| `aws_subnet.public_sub1` | Public subnet in us-east-1a (10.0.1.0/24) |
| `aws_subnet.public_sub2` | Public subnet in us-east-1b (10.0.2.0/24) |
| `aws_subnet.private_sub1` | Private subnet in us-east-1a (10.0.3.0/24) |
| `aws_subnet.private_sub2` | Private subnet in us-east-1b (10.0.4.0/24) |
| `aws_nat_gateway.main_nat` | NAT Gateway for private subnet outbound traffic |
| `aws_eip.nat_eip` | Elastic IP for NAT Gateway |
| `aws_route_table.public_rt` | Route table for public subnets (direct internet via IGW) |
| `aws_route_table.private_rt` | Route table for private subnets (via NAT GW) |
| `aws_security_group.default_sg` | Default security group |
| `aws_instance.app1` | EC2 instance in public subnet 1 |
| `aws_instance.app2` | EC2 instance in public subnet 2 |
| `aws_instance.db1` | EC2 instance in private subnet 1 |
| `aws_instance.db2` | EC2 instance in private subnet 2 |

## Prerequisites

- Terraform >= 1.0
- AWS account
- AWS CLI configured with appropriate credentials

## Usage

1. Initialize Terraform:
   ```bash
   terraform init
   ```

2. Review the plan:
   ```bash
   terraform plan
   ```

3. Apply the configuration:
   ```bash
   terraform apply
   ```

4. Destroy resources (when no longer needed):
   ```bash
   terraform destroy
   ```

## Configuration

| Variable | Description | Default |
|----------|-------------|---------|
| `aws_region` | AWS region for resources | us-east-1 |
| `vpc_cidr` | CIDR block for the VPC | 10.0.0.0/16 |
| `public_subnet_cidrs` | CIDR blocks for public subnets | ["10.0.1.0/24", "10.0.2.0/24"] |
| `private_subnet_cidrs` | CIDR blocks for private subnets | ["10.0.3.0/24", "10.0.4.0/24"] |
| `availability_zones` | Availability zones for subnets | ["us-east-1a", "us-east-1b"] |
| `instance_type` | EC2 instance type | t2.micro |
| `ami_id` | AMI ID for EC2 instances (leave empty to auto-select) | "" (auto-select latest Amazon Linux 2) |

## Data Sources

| Data Source | Description |
|-------------|-------------|
| `aws_ami.amazon_linux` | Fetches latest Amazon Linux 2 AMI |
| `aws_availability_zones.available` | Gets available AZs in the region |
| `aws_caller_identity.current` | Gets current AWS account info |
| `aws_region.current` | Gets current AWS region |

## Notes

- By default, the latest Amazon Linux 2 AMI is selected automatically via data source
- Override with `ami_id` variable if a specific AMI is required
- The default security group has no rules configured - add appropriate inbound/outbound rules as needed
- This configuration is suitable for learning/development purposes