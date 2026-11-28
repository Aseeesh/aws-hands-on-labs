#!/usr/bin/env bash
# Deletes the stack. This fails if the bucket still holds objects or old versions.
set -euo pipefail
export AWS_REGION="${AWS_REGION:-ap-southeast-2}"
STACK="${STACK:-lab-27-stack}"
aws cloudformation delete-stack --stack-name "$STACK"
aws cloudformation wait stack-delete-complete --stack-name "$STACK"
echo "$STACK deleted"
