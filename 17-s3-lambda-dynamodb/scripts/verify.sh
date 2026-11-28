#!/usr/bin/env bash
# Uploads test files and checks that the right rows appear in DynamoDB.
set -euo pipefail
export AWS_REGION="${AWS_REGION:-ap-southeast-2}"
HERE="$(cd "$(dirname "$0")" && pwd)"
BUCKET=$(cat "$HERE/.state"); TABLE=lab-17-file-metadata
WORK=$(mktemp -d); trap 'rm -rf "$WORK"' EXIT
echo "hello from lab 17" > "$WORK/a.txt"
printf 'id,name\n1,keyboard\n' > "$WORK/b.csv"

echo "== upload: two files under uploads/ (one name has a space), one outside it"
aws s3 cp "$WORK/a.txt" "s3://$BUCKET/uploads/hello.txt" --only-show-errors
aws s3 cp "$WORK/b.csv" "s3://$BUCKET/uploads/monthly report.csv" --only-show-errors
aws s3 cp "$WORK/a.txt" "s3://$BUCKET/other/ignored.txt" --only-show-errors
sleep 15

echo "== table rows"
aws dynamodb scan --table-name $TABLE \
  --query 'Items[].[object_key.S,size_bytes.N,content_type.S,uploaded_at.S]' --output table
count() { aws dynamodb scan --table-name $TABLE --select COUNT --query Count --output text; }
has() { [ "$(aws dynamodb get-item --table-name $TABLE --key "{\"object_key\":{\"S\":\"$1\"}}" --query 'Item.object_key.S' --output text)" = "$1" ]; }
has "uploads/hello.txt"          && echo "PASS hello.txt saved"
has "uploads/monthly report.csv" && echo "PASS name with a space decoded"
if has "other/ignored.txt"; then echo "FAIL file outside uploads/ was processed"; exit 1; else echo "PASS file outside uploads/ ignored"; fi

echo "== upload hello.txt again: row count must not change"
BEFORE=$(count)
aws s3 cp "$WORK/a.txt" "s3://$BUCKET/uploads/hello.txt" --only-show-errors
sleep 10
AFTER=$(count)
[ "$BEFORE" = "$AFTER" ] && echo "PASS no duplicate ($AFTER rows)" || { echo "FAIL $BEFORE -> $AFTER"; exit 1; }
