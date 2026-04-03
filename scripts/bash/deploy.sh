#!/bin/bash
# Capstone Project Deployment Script
# This script deploys all CloudFormation stacks in the correct order

set -e

# Configuration
STACK_PREFIX="capstone"
REGION="us-east-1"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

log() {
    echo -e "${GREEN}[$(date +'%Y-%m-%d %H:%M:%S')] $1${NC}"
}

error() {
    echo -e "${RED}[ERROR] $1${NC}"
}

warn() {
    echo -e "${YELLOW}[WARN] $1${NC}"
}

# Function to deploy a CloudFormation stack
deploy_stack() {
    local stack_name=$1
    local template_file=$2
    local parameters=$3

    log "Deploying stack: $stack_name"

    if aws cloudformation describe-stacks --stack-name $stack_name --region $REGION >/dev/null 2>&1; then
        log "Stack $stack_name exists, updating..."
        aws cloudformation update-stack \
            --stack-name $stack_name \
            --template-body file://$template_file \
            --parameters $parameters \
            --capabilities CAPABILITY_NAMED_IAM \
            --region $REGION
    else
        log "Creating new stack: $stack_name"
        aws cloudformation create-stack \
            --stack-name $stack_name \
            --template-body file://$template_file \
            --parameters $parameters \
            --capabilities CAPABILITY_NAMED_IAM \
            --region $REGION
    fi

    log "Waiting for stack $stack_name to complete..."
    aws cloudformation wait stack-create-complete --stack-name $stack_name --region $REGION 2>/dev/null || \
    aws cloudformation wait stack-update-complete --stack-name $stack_name --region $REGION
}

# Main deployment
log "Starting Capstone Project Deployment"

# Deploy VPC
deploy_stack "${STACK_PREFIX}-vpc" "infrastructure/cloudformation/vpc/vpc.yaml" ""

# Get VPC outputs
VPC_ID=$(aws cloudformation describe-stacks --stack-name ${STACK_PREFIX}-vpc --region $REGION --query 'Stacks[0].Outputs[?OutputKey==`VPCId`].OutputValue' --output text)
PUBLIC_SUBNET1=$(aws cloudformation describe-stacks --stack-name ${STACK_PREFIX}-vpc --region $REGION --query 'Stacks[0].Outputs[?OutputKey==`PublicSubnet1Id`].OutputValue' --output text)
PUBLIC_SUBNET2=$(aws cloudformation describe-stacks --stack-name ${STACK_PREFIX}-vpc --region $REGION --query 'Stacks[0].Outputs[?OutputKey==`PublicSubnet2Id`].OutputValue' --output text)
PRIVATE_SUBNET1=$(aws cloudformation describe-stacks --stack-name ${STACK_PREFIX}-vpc --region $REGION --query 'Stacks[0].Outputs[?OutputKey==`PrivateSubnet1Id`].OutputValue' --output text)
PRIVATE_SUBNET2=$(aws cloudformation describe-stacks --stack-name ${STACK_PREFIX}-vpc --region $REGION --query 'Stacks[0].Outputs[?OutputKey==`PrivateSubnet2Id`].OutputValue' --output text)
PRIVATE_SUBNET3=$(aws cloudformation describe-stacks --stack-name ${STACK_PREFIX}-vpc --region $REGION --query 'Stacks[0].Outputs[?OutputKey==`PrivateSubnet3Id`].OutputValue' --output text)
PRIVATE_SUBNET4=$(aws cloudformation describe-stacks --stack-name ${STACK_PREFIX}-vpc --region $REGION --query 'Stacks[0].Outputs[?OutputKey==`PrivateSubnet4Id`].OutputValue' --output text)

# Deploy Security Groups
deploy_stack "${STACK_PREFIX}-security" "infrastructure/cloudformation/security/security-groups.yaml" "ParameterKey=VpcId,ParameterValue=$VPC_ID"

# Get Security Group outputs
ALB_SG=$(aws cloudformation describe-stacks --stack-name ${STACK_PREFIX}-security --region $REGION --query 'Stacks[0].Outputs[?OutputKey==`ALBSecurityGroupId`].OutputValue' --output text)
WEB_SG=$(aws cloudformation describe-stacks --stack-name ${STACK_PREFIX}-security --region $REGION --query 'Stacks[0].Outputs[?OutputKey==`WebServerSecurityGroupId`].OutputValue' --output text)
DB_SG=$(aws cloudformation describe-stacks --stack-name ${STACK_PREFIX}-security --region $REGION --query 'Stacks[0].Outputs[?OutputKey==`DatabaseSecurityGroupId`].OutputValue' --output text)

# Deploy Secrets
# Note: You'll need to provide DB credentials
deploy_stack "${STACK_PREFIX}-secrets" "infrastructure/cloudformation/secrets/secrets.yaml" "ParameterKey=DBUsername,ParameterValue=admin ParameterKey=DBPassword,ParameterValue=YourSecurePassword123!"

# Get Secret ARN
SECRET_ARN=$(aws cloudformation describe-stacks --stack-name ${STACK_PREFIX}-secrets --region $REGION --query 'Stacks[0].Outputs[?OutputKey==`DBCredentialsSecretArn`].OutputValue' --output text)

# Deploy Database
deploy_stack "${STACK_PREFIX}-database" "infrastructure/cloudformation/database/rds.yaml" "ParameterKey=VpcId,ParameterValue=$VPC_ID ParameterKey=PrivateSubnet3Id,ParameterValue=$PRIVATE_SUBNET3 ParameterKey=PrivateSubnet4Id,ParameterValue=$PRIVATE_SUBNET4 ParameterKey=DatabaseSecurityGroupId,ParameterValue=$DB_SG ParameterKey=DBCredentialsSecretArn,ParameterValue=$SECRET_ARN"

# Get DB outputs
DB_ENDPOINT=$(aws cloudformation describe-stacks --stack-name ${STACK_PREFIX}-database --region $REGION --query 'Stacks[0].Outputs[?OutputKey==`DBInstanceEndpoint`].OutputValue' --output text)
DB_PORT=$(aws cloudformation describe-stacks --stack-name ${STACK_PREFIX}-database --region $REGION --query 'Stacks[0].Outputs[?OutputKey==`DBInstancePort`].OutputValue' --output text)

# Deploy Compute
deploy_stack "${STACK_PREFIX}-compute" "infrastructure/cloudformation/compute/compute.yaml" "ParameterKey=VpcId,ParameterValue=$VPC_ID ParameterKey=PublicSubnet1Id,ParameterValue=$PUBLIC_SUBNET1 ParameterKey=PublicSubnet2Id,ParameterValue=$PUBLIC_SUBNET2 ParameterKey=PrivateSubnet1Id,ParameterValue=$PRIVATE_SUBNET1 ParameterKey=PrivateSubnet2Id,ParameterValue=$PRIVATE_SUBNET2 ParameterKey=ALBSecurityGroupId,ParameterValue=$ALB_SG ParameterKey=WebServerSecurityGroupId,ParameterValue=$WEB_SG ParameterKey=DBCredentialsSecretArn,ParameterValue=$SECRET_ARN ParameterKey=DBEndpoint,ParameterValue=$DB_ENDPOINT ParameterKey=DBPort,ParameterValue=$DB_PORT"

# Get ALB DNS
ALB_DNS=$(aws cloudformation describe-stacks --stack-name ${STACK_PREFIX}-compute --region $REGION --query 'Stacks[0].Outputs[?OutputKey==`ALBDNSName`].OutputValue' --output text)

log "Deployment completed successfully!"
log "Application URL: http://$ALB_DNS"
log "Next steps:"
log "1. Update application code on EC2 instances"
log "2. Run data import script"
log "3. Test the application"