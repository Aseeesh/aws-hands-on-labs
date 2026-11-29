#!/usr/bin/env bash
# Deletes only the resources whose IDs deploy.sh and verify.sh recorded in .state.
set -uo pipefail
source "$(dirname "$0")/common.sh"
[ -f "$STATE" ] || { echo "No scripts/.state: nothing recorded to delete."; exit 1; }
source "$STATE"
FAILED=0
run() { "$@" >/dev/null || FAILED=1; }
if [ -n "${IID:-}" ]; then
  run aws ec2 terminate-instances --instance-ids "$IID"
  run aws ec2 wait instance-terminated --instance-ids "$IID"
fi
[ -n "${SG:-}" ]     && run aws ec2 delete-security-group --group-id "$SG"
[ -n "${SUBNET:-}" ] && run aws ec2 delete-subnet --subnet-id "$SUBNET"
[ -n "${NACL:-}" ]   && run aws ec2 delete-network-acl --network-acl-id "$NACL"
[ -n "${RTB:-}" ]    && run aws ec2 delete-route-table --route-table-id "$RTB"
if [ -n "${IGW:-}" ]; then
  run aws ec2 detach-internet-gateway --internet-gateway-id "$IGW" --vpc-id "$VPC"
  run aws ec2 delete-internet-gateway --internet-gateway-id "$IGW"
fi
[ -n "${VPC:-}" ]    && run aws ec2 delete-vpc --vpc-id "$VPC"
if [ $FAILED = 0 ]; then rm -f "$STATE"; echo "Lab 13 resources deleted"; else echo "Some deletes failed (see above). .state kept."; exit 1; fi
