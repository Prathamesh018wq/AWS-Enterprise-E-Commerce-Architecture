# AWS Enterprise E-Commerce Architecture using Terraform

## Project Overview

This project demonstrates an AWS enterprise-style network and database architecture built using Terraform.

The infrastructure is designed with a secure VPC, public and private subnets, NAT instance, private EC2 access through AWS Systems Manager (SSM), and a private Amazon RDS MySQL database.

The project focuses on infrastructure as code, network segmentation, secure database connectivity, and backup recovery testing.

## Architecture Components

| AWS Service | Implementation |
|---|---|
| Amazon VPC | Custom VPC with CIDR 10.20.0.0/16 |
| Public Subnets | Two Availability Zones |
| Private App Subnets | Two Availability Zones |
| Private DB Subnets | Two Availability Zones |
| Internet Gateway | Public subnet connectivity |
| NAT Instance | Outbound internet access for private workloads |
| Amazon EC2 | Private test instance |
| AWS Systems Manager | Secure Session Manager access |
| Amazon RDS | Private MySQL 8.0 database |
| Security Groups | Controlled application and database traffic |
| Terraform | Infrastructure provisioning and management |

## Network Architecture

- Custom VPC with separate public, application, and database subnets.
- Two Availability Zones for subnet distribution.
- Internet Gateway for public network connectivity.
- NAT instance for outbound internet access from private application subnets.
- Private database subnets without direct public access.

## Security Implementation

- RDS configured with `publicly_accessible = false`.
- Database access restricted through security groups.
- MySQL traffic allowed from the application security group.
- Private EC2 instance accessed through AWS Systems Manager Session Manager.
- No public IP required for private EC2 management.
- Encrypted RDS storage.
- IMDSv2 required on the private EC2 instance.

## Database Implementation

- Amazon RDS MySQL 8.0.
- Created an `ecommerce` database.
- Created a `products` table.
- Inserted sample product records.
- Tested SQL SELECT, UPDATE, and DELETE operations.
- Verified database connectivity from private EC2.

## Backup and Disaster Recovery

- Created a manual RDS snapshot.
- Restored a separate RDS instance from the snapshot.
- Connected to the restored database.
- Verified the restored products table and records.
- Deleted the temporary restored database after successful testing.
- Preserved the original database and manual snapshot.

## Terraform Structure

```text
terraform/
├── main.tf
├── networking.tf
├── nat_instance.tf
├── private_test_ec2.tf
├── rds.tf
├── security_groups.tf
├── ssm_iam.tf
├── providers.tf
├── variables.tf
├── output.tf
└── .terraform.lock.hcl
```

## Skills and Key Learnings

- AWS VPC and subnet architecture
- Public and private network segmentation
- Internet Gateway and NAT Instance
- EC2 and Systems Manager
- IAM roles and instance profiles
- Security Groups and network access control
- Amazon RDS MySQL
- SQL CRUD operations
- RDS snapshots and recovery testing
- Terraform infrastructure as code
- AWS troubleshooting and connectivity testing

## Project Limitations

- NAT Instance is a single point of failure.
- Multi-AZ RDS is not enabled.
- Application Load Balancer and Auto Scaling are not included in this implementation.
- This project demonstrates infrastructure and database architecture, not a fully deployed e-commerce application.

## Region

AWS Asia Pacific (Sydney) — `ap-southeast-2`

## Author

Prathamesh Kedar

