#!/usr/bin/env bash
# Destroys what is recorded in the local Terraform state. Terraform asks for approval.
set -euo pipefail
source "$(dirname "$0")/common.sh"
if [ "${AUTO_APPROVE:-}" = 1 ]; then tf destroy -input=false -auto-approve; else tf destroy; fi
