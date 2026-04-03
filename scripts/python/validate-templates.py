#!/usr/bin/env python3
"""
Capstone Project CloudFormation Template Validator
Validates all CloudFormation templates before deployment
"""

import boto3
import os
import sys
from pathlib import Path

def validate_template(template_path, region='us-east-1'):
    """Validate a CloudFormation template"""
    client = boto3.client('cloudformation', region_name=region)

    try:
        with open(template_path, 'r') as f:
            template_body = f.read()

        response = client.validate_template(TemplateBody=template_body)
        print(f"✅ {template_path} - Valid")
        return True
    except Exception as e:
        print(f"❌ {template_path} - Invalid: {str(e)}")
        return False

def main():
    """Main validation function"""
    print("Capstone Project - CloudFormation Template Validation")
    print("=" * 60)

    # Template paths
    templates = [
        'infrastructure/cloudformation/vpc/vpc.yaml',
        'infrastructure/cloudformation/security/security-groups.yaml',
        'infrastructure/cloudformation/secrets/secrets.yaml',
        'infrastructure/cloudformation/database/rds.yaml',
        'infrastructure/cloudformation/compute/compute.yaml'
    ]

    all_valid = True

    for template in templates:
        if not os.path.exists(template):
            print(f"❌ {template} - File not found")
            all_valid = False
            continue

        if not validate_template(template):
            all_valid = False

    print("=" * 60)
    if all_valid:
        print("🎉 All templates are valid!")
        return 0
    else:
        print("❌ Some templates have validation errors. Please fix them before deployment.")
        return 1

if __name__ == '__main__':
    sys.exit(main())