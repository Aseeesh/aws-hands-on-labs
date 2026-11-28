#!/usr/bin/env bash
set -euo pipefail
export AWS_REGION="${AWS_REGION:-ap-southeast-2}"
HERE="$(cd "$(dirname "$0")" && pwd)"
aws cloudformation deploy --stack-name lab-20-stack --template-file "$HERE/../iac/template.yaml" \
  --capabilities CAPABILITY_IAM --tags Project=aws-hands-on-labs Lab=20
