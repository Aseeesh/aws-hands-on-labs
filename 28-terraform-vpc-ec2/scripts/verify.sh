#!/usr/bin/env bash
# Checks the page, checks that a second plan is clean, then makes a manual change
# and confirms Terraform detects and reverses it.
set -euo pipefail
source "$(dirname "$0")/common.sh"
URL=$(tf output -raw url); IID=$(tf output -raw instance_id)
# plan -detailed-exitcode: 0 = no changes, 2 = changes, 1 = error
plan_code() { local c=0; tf plan -input=false -detailed-exitcode -no-color > "$1" 2>&1 || c=$?; echo "$c"; }
name_tag() { aws ec2 describe-tags --filters "Name=resource-id,Values=$IID" Name=key,Values=Name --query 'Tags[0].Value' --output text; }
WORK=$(mktemp -d); trap 'rm -rf "$WORK"' EXIT

echo "== 1. The web page answers"
ok=0
for _ in $(seq 1 36); do
  if curl -s --max-time 5 "$URL" | grep -q "built by Terraform"; then ok=1; break; fi; sleep 5
done
[ $ok = 1 ] && echo "PASS page reachable" || { echo "FAIL page not reachable"; exit 1; }

echo "== 2. Planning again finds nothing to change"
code=$(plan_code "$WORK/clean.txt")
[ "$code" = 0 ] && echo "PASS no changes" || { echo "FAIL plan exit code $code"; cat "$WORK/clean.txt"; exit 1; }

echo "== 3. A change made outside Terraform is detected"
aws ec2 create-tags --resources "$IID" --tags Key=Name,Value=changed-by-hand
code=$(plan_code "$WORK/drift.txt")
[ "$code" = 2 ] || { echo "FAIL plan exit code $code"; cat "$WORK/drift.txt"; exit 1; }
grep -E 'will be updated|"changed-by-hand"|^Plan:' "$WORK/drift.txt"
echo "PASS drift detected"

echo "== 4. Applying restores what the code says"
tf apply -input=false -auto-approve -no-color | grep -E '^Apply complete'
[ "$(name_tag)" = lab-28-web ] && echo "PASS name tag restored" || { echo "FAIL tag is $(name_tag)"; exit 1; }
code=$(plan_code "$WORK/after.txt")
[ "$code" = 0 ] && echo "PASS no changes after restore" || { echo "FAIL plan exit code $code"; exit 1; }
echo "All checks passed."
