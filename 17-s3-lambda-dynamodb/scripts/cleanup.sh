#!/usr/bin/env bash
set -uo pipefail
export AWS_REGION="${AWS_REGION:-ap-southeast-2}"
HERE="$(cd "$(dirname "$0")" && pwd)"
BUCKET=$(cat "$HERE/.state") || exit 1
aws s3 rm "s3://$BUCKET" --recursive
aws s3api delete-bucket --bucket "$BUCKET"
aws lambda delete-function --function-name lab-17-processor
aws logs delete-log-group --log-group-name /aws/lambda/lab-17-processor
aws dynamodb delete-table --table-name lab-17-file-metadata --query TableDescription.TableStatus --output text
aws iam delete-role-policy --role-name lab-17-lambda-role --policy-name lab-17-access
aws iam detach-role-policy --role-name lab-17-lambda-role --policy-arn arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole
aws iam delete-role --role-name lab-17-lambda-role
rm -f "$HERE/.state"
echo "Cleanup commands finished; check for errors above, then verify with cleanup.md"
