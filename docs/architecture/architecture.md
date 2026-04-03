# Capstone Project Architecture

## Overview

This document describes the architecture of the AWS Cloud Architecting Capstone project, which demonstrates a highly available PHP application with MySQL database using AWS best practices.

## Architecture Diagram

![Capstone Architecture](image/capstone.png)

## Components

### Networking

- **VPC**: 10.0.0.0/16 CIDR block
- **Availability Zones**: 2 AZs for high availability
- **Subnets**:
  - 2 Public subnets (ALB)
  - 2 Private subnets (Web servers)
  - 2 Private subnets (Database)
- **Internet Gateway**: For public access
- **NAT Gateway**: For private subnet outbound traffic

### Security

- **Security Groups**:
  - ALB SG: Allows HTTP/HTTPS from anywhere
  - Web Server SG: Allows traffic from ALB only
  - Database SG: Allows MySQL from web servers only
- **IAM Roles**: EC2 instances can access Secrets Manager
- **No Public Access**: Web servers and database are private

### Compute

- **EC2 Instances**: t3.micro (configurable)
- **Auto Scaling Group**: 2-4 instances, CPU-based scaling
- **Launch Template**: Pre-configured with PHP and Apache
- **Application Load Balancer**: Distributes traffic across instances

### Database

- **RDS MySQL**: Multi-AZ for high availability
- **Storage**: 20GB, encrypted
- **Backups**: 7-day retention
- **Credentials**: Stored in Secrets Manager

### Application

- **PHP 8.0**: Web application framework
- **Apache**: Web server
- **AWS SDK**: For accessing Secrets Manager
- **Health Checks**: /health.php endpoint

## Data Flow

1. User requests → ALB (public)
2. ALB → Web servers (private)
3. Web servers → Secrets Manager (credentials)
4. Web servers → RDS (data queries)
5. Response flows back through the same path

## High Availability Features

- Multi-AZ deployment for RDS and EC2
- Auto scaling based on CPU utilization
- Load balancing across instances
- Health checks and automatic recovery

## Security Features

- Private subnets for sensitive resources
- Security groups with minimal required access
- Encrypted database storage
- Secure credential management via Secrets Manager
- No direct internet access to application servers
