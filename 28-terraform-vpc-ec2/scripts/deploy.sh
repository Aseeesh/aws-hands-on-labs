#!/usr/bin/env bash
# Lab 28 - shows the plan, asks for approval, then applies exactly that plan.
set -euo pipefail
source "$(dirname "$0")/common.sh"
tf init -input=false
tf fmt -check
tf validate
WORK=$(mktemp -d); trap 'rm -rf "$WORK"' EXIT   # plan files can hold private values
tf plan -input=false -out="$WORK/lab28.tfplan"
if [ "${AUTO_APPROVE:-}" != 1 ]; then
  read -r -p "Apply this plan? Type yes: " answer
  [ "$answer" = yes ] || { echo "Nothing applied."; exit 1; }
fi
tf apply -input=false "$WORK/lab28.tfplan"
echo "Deployed. The server is billing now. Run verify.sh, then cleanup.sh."
