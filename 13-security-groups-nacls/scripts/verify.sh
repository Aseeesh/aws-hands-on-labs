#!/usr/bin/env bash
# Changes one rule at a time and checks whether the web page can still be reached.
# Leaves the final "working" rules in place. It resets its own rules at the start
# so it can be rerun, but only a first run has been tested.
set -euo pipefail
source "$(dirname "$0")/common.sh"
source "$STATE"
IP=$(aws ec2 describe-instances --instance-ids "$IID" --query 'Reservations[0].Instances[0].PublicIpAddress' --output text)

get() { curl -s --max-time 5 "http://$IP/" 2>/dev/null | grep -q "hello from lab 13"; }
# Rule changes take a few seconds, so "open" retries and "blocked" waits, then needs 3 failures.
expect_open() { for _ in $(seq 1 24); do if get; then echo "PASS (reachable) $1"; return; fi; sleep 5; done; echo "FAIL expected reachable: $1"; exit 1; }
expect_blocked() { sleep 20; for _ in 1 2 3; do if get; then echo "FAIL expected blocked: $1"; exit 1; fi; sleep 3; done; echo "PASS (blocked)   $1"; }
nacl_rule() { # direction number allow|deny from-port to-port
  aws ec2 create-network-acl-entry --network-acl-id "$NACL" "--$1" --rule-number "$2" --rule-action "$3" \
    --protocol tcp --port-range "From=$4,To=$5" --cidr-block "$MYCIDR"; }
nacl_delete() { aws ec2 delete-network-acl-entry --network-acl-id "$NACL" "--$1" --rule-number "$2" 2>/dev/null || true; }
sg_in() { aws ec2 "$1-security-group-ingress" --group-id "$SG" --protocol tcp --port 80 --cidr "$MYCIDR" --query Return --output text >/dev/null; }
assoc() { aws ec2 describe-network-acls --filters "Name=association.subnet-id,Values=$SUBNET" \
  --query "NetworkAcls[0].Associations[?SubnetId=='$SUBNET'].NetworkAclAssociationId | [0]" --output text; }
use_nacl() { aws ec2 replace-network-acl-association --association-id "$(assoc)" --network-acl-id "$1" --query NewAssociationId --output text >/dev/null; }
sg_egress_count() { aws ec2 describe-security-groups --group-ids "$SG" --query 'length(SecurityGroups[0].IpPermissionsEgress)' --output text; }
ALL_OUT='IpProtocol=-1,IpRanges=[{CidrIp=0.0.0.0/0}]'

DEFAULT_NACL=$(aws ec2 describe-network-acls --filters "Name=vpc-id,Values=$VPC" Name=default,Values=true --query 'NetworkAcls[0].NetworkAclId' --output text)
# Reset to the starting point.
use_nacl "$DEFAULT_NACL"
if ! grep -q '^NACL=' "$STATE"; then
  NACL=$(aws ec2 create-network-acl --vpc-id "$VPC" --tag-specifications "$(tags network-acl lab-13-nacl)" --query NetworkAcl.NetworkAclId --output text)
  save NACL "$NACL"
fi
for n in 90 100 110; do nacl_delete ingress $n; done; nacl_delete egress 100
[ "$(sg_egress_count)" = 0 ] && aws ec2 authorize-security-group-egress --group-id "$SG" --ip-permissions "$ALL_OUT" --query Return --output text >/dev/null

echo "== Part 1: baseline (default NACL allows everything)"
expect_open    "1. security group allows port 80"

echo "== Part 2: NACLs are stateless"
nacl_rule ingress 100 allow 80 80
use_nacl "$NACL"
expect_blocked "2. custom NACL allows port 80 in, nothing out"
nacl_rule egress 100 allow 1024 65535
expect_open    "3. added outbound allow for the client's temporary ports"

echo "== Part 3: NACL rules are checked in number order; the first match wins"
nacl_rule ingress 90 deny 80 80
expect_blocked "4. deny is rule 90, allow is rule 100"
nacl_delete ingress 90
nacl_rule ingress 110 deny 80 80
expect_open    "5. same deny moved to rule 110"
nacl_delete ingress 110

echo "== Part 4: security groups"
sg_in revoke
expect_blocked "6. NACL allows, but the security group has no inbound rule"
sg_in authorize
aws ec2 revoke-security-group-egress --group-id "$SG" --ip-permissions "$ALL_OUT" --query Return --output text >/dev/null
echo "security group outbound rules now: $(sg_egress_count)"
expect_open    "7. security group has NO outbound rules; replies still leave (stateful)"
echo "All 7 checks passed."
