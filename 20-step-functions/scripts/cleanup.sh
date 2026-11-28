#!/usr/bin/env bash
set -euo pipefail
export AWS_REGION="${AWS_REGION:-ap-southeast-2}"
aws cloudformation delete-stack --stack-name lab-20-stack
aws cloudformation wait stack-delete-complete --stack-name lab-20-stack
echo "lab-20-stack deleted"
