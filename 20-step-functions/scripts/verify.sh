#!/usr/bin/env bash
# Runs one execution per path and checks the final status, outcome state and number of attempts.
set -euo pipefail
export AWS_REGION="${AWS_REGION:-ap-southeast-2}"
ARN=$(aws cloudformation describe-stacks --stack-name lab-20-stack --query 'Stacks[0].Outputs[0].OutputValue' --output text)
FAILED=0
run() {  # name, input, expected status, expected last state, expected Lambda attempts
  local ex status last tries
  ex=$(aws stepfunctions start-execution --state-machine-arn "$ARN" --name "$1-$(date +%s)" --input "$2" --query executionArn --output text)
  status=RUNNING
  for _ in $(seq 30); do
    status=$(aws stepfunctions describe-execution --execution-arn "$ex" --query status --output text)
    [ "$status" != RUNNING ] && break; sleep 2
  done
  last=$(aws stepfunctions get-execution-history --execution-arn "$ex" --output json |
    python3 -c 'import json,sys;print([e["stateEnteredEventDetails"]["name"] for e in json.load(sys.stdin)["events"] if "stateEnteredEventDetails" in e][-1])')
  tries=$(aws stepfunctions get-execution-history --execution-arn "$ex" --output json |
    python3 -c 'import json,sys;print(sum(e["type"]=="LambdaFunctionScheduled" for e in json.load(sys.stdin)["events"]))')
  if [ "$status $last $tries" = "$3 $4 $5" ]; then r=PASS; else r=FAIL; FAILED=1; fi
  echo "$r $1: status=$status ended_at=$last lambda_attempts=$tries"
}
run small-order   '{"order_id":"A1","amount":250}'          SUCCEEDED AutoApprove      1
run limit-order   '{"order_id":"A2","amount":1000}'         SUCCEEDED AutoApprove      1
run large-order   '{"order_id":"A3","amount":5000}'         SUCCEEDED FlagForReview    1
run invalid-order '{"order_id":"A4","amount":-5}'           FAILED    OrderRejected    1
run retry-order   '{"order_id":"A5","simulate":"transient"}' FAILED   ProcessingFailed 3
exit $FAILED
