#!/usr/bin/env bash
# Shows stack status and resources, then checks for drift (manual changes made outside CloudFormation).
set -euo pipefail
export AWS_REGION="${AWS_REGION:-ap-southeast-2}"
STACK="${STACK:-lab-27-stack}"
echo "== status: $(aws cloudformation describe-stacks --stack-name $STACK --query 'Stacks[0].StackStatus' --output text)"
aws cloudformation list-stack-resources --stack-name $STACK \
  --query 'StackResourceSummaries[].[LogicalResourceId,ResourceType,ResourceStatus]' --output table
ID=$(aws cloudformation detect-stack-drift --stack-name $STACK --query StackDriftDetectionId --output text)
for _ in $(seq 60); do
  S=$(aws cloudformation describe-stack-drift-detection-status --stack-drift-detection-id $ID --query DetectionStatus --output text)
  [ "$S" != DETECTION_IN_PROGRESS ] && break; sleep 3
done
[ "$S" = DETECTION_COMPLETE ] || { echo "drift detection: $S"; exit 1; }
echo "== drift: $(aws cloudformation describe-stack-drift-detection-status --stack-drift-detection-id $ID --query StackDriftStatus --output text)"
