#!/bin/bash
# Data Import Script for Capstone Project
# This script creates a temporary EC2 instance to import SQL dump into RDS

set -e

# Configuration
REGION="us-east-1"
STACK_PREFIX="capstone"
DUMP_FILE="data/capstone_dump.sql"  # Path to your SQL dump file

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
NC='\033[0m'

log() {
    echo -e "${GREEN}[$(date +'%Y-%m-%d %H:%M:%S')] $1${NC}"
}

error() {
    echo -e "${RED}[ERROR] $1${NC}"
}

# Get stack outputs
get_output() {
    local stack_name=$1
    local output_key=$2
    aws cloudformation describe-stacks --stack-name $stack_name --region $REGION \
        --query "Stacks[0].Outputs[?OutputKey=='$output_key'].OutputValue" --output text
}

# Get required values from CloudFormation stacks
VPC_ID=$(get_output "${STACK_PREFIX}-vpc" "VPCId")
PRIVATE_SUBNET1=$(get_output "${STACK_PREFIX}-vpc" "PrivateSubnet1Id")
WEB_SG=$(get_output "${STACK_PREFIX}-security" "WebServerSecurityGroupId")
SECRET_ARN=$(get_output "${STACK_PREFIX}-secrets" "DBCredentialsSecretArn")
DB_ENDPOINT=$(get_output "${STACK_PREFIX}-database" "DBInstanceEndpoint")
DB_PORT=$(get_output "${STACK_PREFIX}-database" "DBInstancePort")

log "Retrieved stack outputs successfully"

# Create temporary EC2 instance for import
INSTANCE_ID=$(aws ec2 run-instances \
    --image-id ami-0abcdef1234567890 \  # Amazon Linux 2 AMI
    --count 1 \
    --instance-type t3.micro \
    --key-name your-key-pair \  # Replace with your key pair
    --security-group-ids $WEB_SG \
    --subnet-id $PRIVATE_SUBNET1 \
    --iam-instance-profile Name=CapstoneEC2Role \
    --user-data '#!/bin/bash
yum update -y
yum install -y mysql awscli
# Install AWS CLI v2 if not already
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip
./aws/install' \
    --region $REGION \
    --query 'Instances[0].InstanceId' \
    --output text)

log "Created temporary EC2 instance: $INSTANCE_ID"

# Wait for instance to be running
log "Waiting for instance to be running..."
aws ec2 wait instance-running --instance-ids $INSTANCE_ID --region $REGION

# Get instance private IP
INSTANCE_IP=$(aws ec2 describe-instances \
    --instance-ids $INSTANCE_ID \
    --region $REGION \
    --query 'Reservations[0].Instances[0].PrivateIpAddress' \
    --output text)

log "Instance private IP: $INSTANCE_IP"

# Wait a bit for user data to complete
sleep 120

# Retrieve DB credentials
DB_CREDS=$(aws secretsmanager get-secret-value \
    --secret-id $SECRET_ARN \
    --region $REGION \
    --query 'SecretString' \
    --output text)

DB_USER=$(echo $DB_CREDS | jq -r '.username')
DB_PASS=$(echo $DB_CREDS | jq -r '.password')

# Copy SQL dump to instance
log "Copying SQL dump to instance..."
scp -i your-key-pair.pem -o StrictHostKeyChecking=no $DUMP_FILE ec2-user@$INSTANCE_IP:/tmp/dump.sql

# Run import command via SSM (since no public access)
log "Running data import..."

# Create database first
aws ssm send-command \
    --document-name "AWS-RunShellScript" \
    --targets "Key=instanceids,Values=$INSTANCE_ID" \
    --parameters "commands=[
        'mysql -h $DB_ENDPOINT -P $DB_PORT -u $DB_USER -p$DB_PASS -e \"CREATE DATABASE IF NOT EXISTS capstone_db;\"',
        'mysql -h $DB_ENDPOINT -P $DB_PORT -u $DB_USER -p$DB_PASS capstone_db < /tmp/dump.sql'
    ]" \
    --region $REGION

# Wait for command to complete
sleep 30

log "Data import completed"

# Terminate temporary instance
log "Terminating temporary instance..."
aws ec2 terminate-instances --instance-ids $INSTANCE_ID --region $REGION

log "Data import process completed successfully!"