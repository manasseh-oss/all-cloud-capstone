# Capstone Project Deployment Guide

![Deployment Diagram](image/all-cloud-deployment.png)

## Prerequisites

1. **AWS Account**: Active AWS account with appropriate permissions
2. **AWS CLI**: Installed and configured
   ```bash
   aws configure
   ```
3. **Key Pair**: EC2 key pair for SSH access (if needed)
4. **Python 3**: For validation script
5. **SQL Dump**: Your database dump file in `data/` directory

## Pre-Deployment Steps

1. **Update AMI IDs**: In `compute.yaml`, update the AMI ID to the latest Amazon Linux 2 AMI for your region
2. **Update Key Pair**: In deployment scripts, replace `your-key-pair` with your actual key pair name
3. **Set Database Password**: In `deploy.sh`, update the DB password parameter
4. **Validate Templates**:
   ```bash
   python scripts/python/validate-templates.py
   ```

## Deployment Steps

### 1. Make Scripts Executable

```bash
chmod +x scripts/bash/deploy.sh
chmod +x scripts/bash/import-data.sh
```

### 2. Deploy Infrastructure

```bash
./scripts/bash/deploy.sh
```

This script will deploy all CloudFormation stacks in order:

- VPC and networking
- Security groups
- Secrets Manager
- RDS database
- EC2 Auto Scaling Group and ALB

### 3. Update Application Code

After deployment, update the application code on running instances:

1. Get instance IDs from the Auto Scaling Group
2. Use AWS Systems Manager or SSH to update code
3. Copy application files to `/var/www/html/`

### 4. Import Data

```bash
./scripts/bash/import-data.sh
```

This creates a temporary EC2 instance, imports your SQL dump, then terminates the instance.

## Post-Deployment Verification

1. **Check ALB DNS**: Get the ALB DNS name from CloudFormation outputs
2. **Test Application**: Access `http://<alb-dns>` in browser
3. **Verify Database**: Check if data is displayed correctly
4. **Test Auto Scaling**: Monitor CPU usage and scaling events

## Monitoring

- **CloudWatch**: Monitor EC2, RDS, and ALB metrics
- **CloudTrail**: Audit API calls
- **RDS Monitoring**: Database performance metrics
- **ALB Access Logs**: Request patterns

## Troubleshooting

### Common Issues

1. **Stack Creation Fails**
   - Check CloudFormation events for error details
   - Verify parameter values and permissions

2. **Application Not Loading**
   - Check ALB target group health
   - Verify security groups allow traffic
   - Check EC2 instance logs via CloudWatch

3. **Database Connection Issues**
   - Verify Secrets Manager access
   - Check RDS security group
   - Confirm endpoint and credentials

4. **Data Import Fails**
   - Check SQL dump file syntax
   - Verify database permissions
   - Check temporary instance logs

### Logs and Debugging

- **CloudFormation Logs**: Use AWS Console or CLI
- **EC2 Logs**: `/var/log/httpd/error_log` and `/var/log/messages`
- **RDS Logs**: Available in RDS console
- **SSM Session Manager**: For accessing private instances

## Cleanup

To avoid charges, delete all resources when done:

```bash
# Delete stacks in reverse order
aws cloudformation delete-stack --stack-name capstone-compute
aws cloudformation delete-stack --stack-name capstone-database
aws cloudformation delete-stack --stack-name capstone-secrets
aws cloudformation delete-stack --stack-name capstone-security
aws cloudformation delete-stack --stack-name capstone-vpc
```

## Cost Estimation

- **EC2**: ~$10-20/month (2 t3.micro instances)
- **RDS**: ~$20-30/month (db.t3.micro, Multi-AZ)
- **ALB**: ~$20/month
- **Secrets Manager**: ~$0.40/month
- **NAT Gateway**: ~$35/month
- **Data Transfer**: Variable

Total estimated cost: $85-105/month for a basic setup.
