#!/usr/bin/env bash
# Runs every query in queries/ over the last 24 hours (override with HOURS=n).
set -euo pipefail
export AWS_REGION="${AWS_REGION:-ap-southeast-2}"
HERE="$(cd "$(dirname "$0")" && pwd)"
END=$(date +%s); START=$((END - ${HOURS:-24} * 3600))
GROUPS_=(/aws/lambda/lab-09-hello /aws/lambda/lab-10-api-handler /aws/lambda/lab-17-processor /aws/lambda/lab-19-heartbeat)
for f in "$HERE"/../queries/*.txt; do
  echo "=== $(basename "$f" .txt)"
  ID=$(aws logs start-query --log-group-names "${GROUPS_[@]}" --start-time $START --end-time $END \
       --query-string "$(cat "$f")" --query queryId --output text)
  for _ in $(seq 60); do
    STATUS=$(aws logs get-query-results --query-id "$ID" --query status --output text)
    case $STATUS in Complete) break;; Failed|Cancelled|Timeout) echo "query $STATUS"; exit 1;; esac
    sleep 2
  done
  [ "$STATUS" = Complete ] || { echo "query did not finish"; exit 1; }
  aws logs get-query-results --query-id "$ID" --output json | python3 -c '
import json,sys
r=json.load(sys.stdin)
for row in r["results"]:
    print("  ".join(c["field"]+"="+c["value"].strip() for c in row if c["field"]!="@ptr"))
s=r["statistics"]
print("(%d rows; scanned %d bytes, matched %d records)"%(len(r["results"]),s["bytesScanned"],s["recordsMatched"]))'
done
