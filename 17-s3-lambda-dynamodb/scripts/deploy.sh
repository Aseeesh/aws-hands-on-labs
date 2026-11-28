#!/usr/bin/env bash
# Lab 17 - S3 upload -> Lambda -> DynamoDB.
set -euo pipefail
export AWS_REGION="${AWS_REGION:-ap-southeast-2}"
HERE="$(cd "$(dirname "$0")" && pwd)"
FN=lab-17-processor
ROLE=lab-17-lambda-role
TABLE=lab-17-file-metadata
[ -f "$HERE/.state" ] && { echo "Already deployed (scripts/.state exists). Run cleanup.sh first."; exit 1; }
ACCOUNT=$(aws sts get-caller-identity --query Account --output text)
BUCKET="lab-17-uploads-$(openssl rand -hex 3)"
echo "$BUCKET" > "$HERE/.state"
WORK=$(mktemp -d); trap 'rm -rf "$WORK"' EXIT

echo "== 1. Private S3 bucket: $BUCKET"
aws s3api create-bucket --bucket "$BUCKET" --create-bucket-configuration LocationConstraint="$AWS_REGION" --query Location --output text
aws s3api put-public-access-block --bucket "$BUCKET" --public-access-block-configuration \
  BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true
aws s3api put-bucket-tagging --bucket "$BUCKET" --tagging 'TagSet=[{Key=Project,Value=aws-hands-on-labs},{Key=Lab,Value=17}]'

echo "== 2. DynamoDB table (on-demand)"
aws dynamodb create-table --table-name $TABLE --billing-mode PAY_PER_REQUEST \
  --attribute-definitions AttributeName=object_key,AttributeType=S \
  --key-schema AttributeName=object_key,KeyType=HASH \
  --tags Key=Project,Value=aws-hands-on-labs Key=Lab,Value=17 --query TableDescription.TableName --output text
aws dynamodb wait table-exists --table-name $TABLE
TABLE_ARN=$(aws dynamodb describe-table --table-name $TABLE --query Table.TableArn --output text)

echo "== 3. Least-privilege role"
aws iam create-role --role-name $ROLE \
  --assume-role-policy-document '{"Version":"2012-10-17","Statement":[{"Effect":"Allow","Principal":{"Service":"lambda.amazonaws.com"},"Action":"sts:AssumeRole"}]}' \
  --tags Key=Project,Value=aws-hands-on-labs Key=Lab,Value=17 --query Role.RoleName --output text
aws iam attach-role-policy --role-name $ROLE --policy-arn arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole
cat > "$WORK/policy.json" <<JSON
{"Version":"2012-10-17","Statement":[
 {"Effect":"Allow","Action":"s3:GetObject","Resource":"arn:aws:s3:::$BUCKET/uploads/*"},
 {"Effect":"Allow","Action":"dynamodb:PutItem","Resource":"$TABLE_ARN"}]}
JSON
aws iam put-role-policy --role-name $ROLE --policy-name lab-17-access --policy-document "file://$WORK/policy.json"
ROLE_ARN=$(aws iam get-role --role-name $ROLE --query Role.Arn --output text)
sleep 15   # IAM is eventually consistent

echo "== 4. Lambda function"
(cd "$HERE/../src" && zip -q -j "$WORK/fn.zip" lambda_function.py)
aws lambda create-function --function-name $FN --runtime python3.13 --handler lambda_function.lambda_handler \
  --role "$ROLE_ARN" --zip-file "fileb://$WORK/fn.zip" --timeout 10 --memory-size 128 \
  --environment "Variables={TABLE_NAME=$TABLE}" \
  --tags Project=aws-hands-on-labs,Lab=17 --query '{Name:FunctionName,Runtime:Runtime}' --output table
aws lambda wait function-active-v2 --function-name $FN
FN_ARN=$(aws lambda get-function --function-name $FN --query Configuration.FunctionArn --output text)

echo "== 5. Allow only this bucket (in this account) to invoke the function"
aws lambda add-permission --function-name $FN --statement-id s3-invoke --action lambda:InvokeFunction \
  --principal s3.amazonaws.com --source-arn "arn:aws:s3:::$BUCKET" --source-account "$ACCOUNT" \
  --query Statement --output text >/dev/null

echo "== 6. S3 notification for uploads/"
cat > "$WORK/notify.json" <<JSON
{"LambdaFunctionConfigurations":[{"Id":"lab-17-on-upload","LambdaFunctionArn":"$FN_ARN",
 "Events":["s3:ObjectCreated:*"],"Filter":{"Key":{"FilterRules":[{"Name":"prefix","Value":"uploads/"}]}}}]}
JSON
aws s3api put-bucket-notification-configuration --bucket "$BUCKET" --notification-configuration "file://$WORK/notify.json"
echo "Deployed. Run verify.sh to test it."
