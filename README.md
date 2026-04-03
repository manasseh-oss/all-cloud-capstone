# AWS Cloud Architecting Capstone Project

This project demonstrates the implementation of a highly available PHP web application with MySQL database on AWS, following cloud architecture best practices.

## Project Overview

The capstone project builds a scalable, secure, and highly available web application that:

- Uses AWS CloudFormation for Infrastructure as Code
- Implements multi-AZ architecture for high availability
- Secures resources with proper networking and access controls
- Uses AWS Secrets Manager for credential management
- Demonstrates load balancing and auto scaling
- Imports data from SQL dumps into RDS

## Architecture

![Capstone Architecture](docs/architecture/image/capstone.png)

- **Frontend**: Application Load Balancer distributing traffic
- **Application**: PHP application on EC2 instances in Auto Scaling Group
- **Database**: Multi-AZ RDS MySQL instance
- **Security**: VPC with private/public subnets, security groups, IAM roles
- **Secrets**: AWS Secrets Manager for database credentials

## Deployment

![Deployment Diagram](docs/deployment/image/all-cloud-deployment.png)

## Directory Structure

```
├── infrastructure/           # CloudFormation templates
│   └── cloudformation/
│       ├── vpc/             # VPC, subnets, gateways
│       ├── security/        # Security groups
│       ├── database/        # RDS MySQL
│       ├── compute/         # EC2, ASG, ALB
│       └── secrets/         # Secrets Manager
├── application/             # PHP application code
│   ├── src/                # PHP files
│   └── config/             # Configuration files
├── scripts/                 # Deployment and utility scripts
│   ├── bash/               # Shell scripts
│   └── python/             # Python utilities
├── data/                   # SQL dump files
└── docs/                   # Documentation
    ├── architecture/       # Architecture diagrams and plans
    └── deployment/         # Deployment guides
```

## Quick Start

1. **Prerequisites**: AWS CLI configured, Python 3, key pair
2. **Validate**: `python scripts/python/validate-templates.py`
3. **Deploy**: `./scripts/bash/deploy.sh`
4. **Import Data**: `./scripts/bash/import-data.sh`
5. **Test**: Access ALB DNS in browser

## Key Features

- ✅ Multi-AZ high availability
- ✅ Auto scaling based on CPU utilization
- ✅ Secure private networking
- ✅ Encrypted database storage
- ✅ Secret credential management
- ✅ Load balancing
- ✅ Infrastructure as Code
- ✅ Automated deployment scripts

## AWS Services Used

- VPC, Subnets, Internet Gateway, NAT Gateway
- EC2, Auto Scaling Groups
- Application Load Balancer
- RDS MySQL
- Secrets Manager
- IAM, CloudFormation

## Security

- No public access to application servers or database
- Security groups with minimal required access
- IAM roles with least privilege
- Encrypted data at rest
- Secure credential storage

## Documentation

- [Architecture Overview](docs/architecture/architecture.md)
- [Deployment Guide](docs/deployment/deployment-guide.md)

## Cleanup

Run the cleanup commands in the deployment guide to avoid ongoing charges.
