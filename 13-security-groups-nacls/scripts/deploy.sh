#!/usr/bin/env bash
# Lab 13 - an isolated VPC with one web server to test security groups and NACLs against.
set -euo pipefail
source "$(dirname "$0")/common.sh"
[ -f "$STATE" ] && { echo "Already deployed (scripts/.state exists). Run cleanup.sh first."; exit 1; }
MYCIDR=$(my_cidr)
AMI=$(aws ec2 describe-images --owners amazon \
  --filters 'Name=name,Values=al2023-ami-2023.*-kernel-*-x86_64' Name=state,Values=available \
  --query 'sort_by(Images,&CreationDate)[-1].ImageId' --output text)
save MYCIDR "$MYCIDR"

echo "== 1. VPC, public subnet, internet gateway, route"
VPC=$(aws ec2 create-vpc --cidr-block 10.13.0.0/16 --tag-specifications "$(tags vpc lab-13-vpc)" --query Vpc.VpcId --output text); save VPC "$VPC"
aws ec2 wait vpc-available --vpc-ids "$VPC"
SUBNET=$(aws ec2 create-subnet --vpc-id "$VPC" --cidr-block 10.13.1.0/24 --tag-specifications "$(tags subnet lab-13-subnet)" --query Subnet.SubnetId --output text); save SUBNET "$SUBNET"
IGW=$(aws ec2 create-internet-gateway --tag-specifications "$(tags internet-gateway lab-13-igw)" --query InternetGateway.InternetGatewayId --output text); save IGW "$IGW"
aws ec2 attach-internet-gateway --internet-gateway-id "$IGW" --vpc-id "$VPC"
RTB=$(aws ec2 create-route-table --vpc-id "$VPC" --tag-specifications "$(tags route-table lab-13-rt)" --query RouteTable.RouteTableId --output text); save RTB "$RTB"
aws ec2 create-route --route-table-id "$RTB" --destination-cidr-block 0.0.0.0/0 --gateway-id "$IGW" --query Return --output text >/dev/null
aws ec2 associate-route-table --route-table-id "$RTB" --subnet-id "$SUBNET" --query AssociationId --output text >/dev/null

echo "== 2. Security group: port 80 from your address only"
SG=$(aws ec2 create-security-group --group-name lab-13-web-sg --description "Lab 13 web: HTTP from my IP only" --vpc-id "$VPC" \
  --tag-specifications "$(tags security-group lab-13-web-sg)" --query GroupId --output text); save SG "$SG"
aws ec2 authorize-security-group-ingress --group-id "$SG" --protocol tcp --port 80 --cidr "$MYCIDR" --query Return --output text >/dev/null

echo "== 3. t3.micro web server (no key pair, no IAM role, IMDSv2 only)"
IID=$(aws ec2 run-instances --image-id "$AMI" --instance-type t3.micro --count 1 \
  --network-interfaces "DeviceIndex=0,SubnetId=$SUBNET,Groups=$SG,AssociatePublicIpAddress=true" \
  --metadata-options HttpTokens=required --user-data "file://$HERE/../src/user-data.sh" \
  --tag-specifications "$(tags instance lab-13-web)" "$(tags volume lab-13-web)" \
  --query 'Instances[0].InstanceId' --output text); save IID "$IID"
aws ec2 wait instance-running --instance-ids "$IID"
echo "Deployed. The instance is billing now. Run verify.sh, then cleanup.sh."
