#!/usr/bin/env bash
# Create or update the stack through a change set, showing the changes before applying them.
# Usage: deploy.sh [Enabled|Suspended]    (STACK=name to override the stack name)
set -euo pipefail
export AWS_REGION="${AWS_REGION:-ap-southeast-2}"
HERE="$(cd "$(dirname "$0")" && pwd)"
STACK="${STACK:-lab-27-stack}"
VERSIONING="${1:-Suspended}"
if aws cloudformation describe-stacks --stack-name "$STACK" >/dev/null 2>&1; then TYPE=UPDATE; else TYPE=CREATE; fi
SET="lab-27-$(date +%s)"
echo "== $TYPE change set for $STACK (VersioningStatus=$VERSIONING)"
aws cloudformation create-change-set --stack-name "$STACK" --change-set-name "$SET" --change-set-type $TYPE \
  --template-body "file://$HERE/../iac/template.yaml" \
  --parameters ParameterKey=VersioningStatus,ParameterValue="$VERSIONING" \
  --tags Key=Project,Value=aws-hands-on-labs Key=Lab,Value=27 --query Id --output text >/dev/null
if ! aws cloudformation wait change-set-create-complete --stack-name "$STACK" --change-set-name "$SET" 2>/dev/null; then
  aws cloudformation describe-change-set --stack-name "$STACK" --change-set-name "$SET" --query StatusReason --output text
  aws cloudformation delete-change-set --stack-name "$STACK" --change-set-name "$SET"
  echo "Change set not applied."; exit 1
fi
aws cloudformation describe-change-set --stack-name "$STACK" --change-set-name "$SET" \
  --query 'Changes[].ResourceChange.[Action,LogicalResourceId,ResourceType,Replacement]' --output table
aws cloudformation execute-change-set --stack-name "$STACK" --change-set-name "$SET"
W=stack-create-complete; [ $TYPE = UPDATE ] && W=stack-update-complete
aws cloudformation wait $W --stack-name "$STACK"
aws cloudformation describe-stacks --stack-name "$STACK" \
  --query 'Stacks[0].[StackStatus,Outputs[].[OutputKey,OutputValue]]' --output text
