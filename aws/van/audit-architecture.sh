#!/usr/bin/env bash
# Read-only inventory of Van's AWS infrastructure. Requires AWS CLI login.
set -euo pipefail
REGION="${AWS_REGION:-ap-southeast-1}"
VPC_NAME="${VPC_NAME:-cloudstack-vpc}"
MGMT_IP="${MGMT_IP:-10.20.10.10}"
command -v aws >/dev/null || { echo "AWS CLI not installed" >&2; exit 1; }
echo "=== VPC ==="
aws ec2 describe-vpcs --region "$REGION" --filters "Name=tag:Name,Values=$VPC_NAME" --query 'Vpcs[].{ID:VpcId,CIDR:CidrBlock,State:State}' --output table
VPC_ID="$(aws ec2 describe-vpcs --region "$REGION" --filters "Name=tag:Name,Values=$VPC_NAME" --query 'Vpcs[0].VpcId' --output text)"
[[ "$VPC_ID" != "None" && -n "$VPC_ID" ]] || { echo "VPC not found" >&2; exit 1; }
echo "=== Subnets ==="
aws ec2 describe-subnets --region "$REGION" --filters "Name=vpc-id,Values=$VPC_ID" --query 'Subnets[].{ID:SubnetId,CIDR:CidrBlock,AZ:AvailabilityZone}' --output table
echo "=== Route tables ==="
aws ec2 describe-route-tables --region "$REGION" --filters "Name=vpc-id,Values=$VPC_ID" --query 'RouteTables[].{ID:RouteTableId,Routes:Routes[].{Destination:DestinationCidrBlock,NAT:NatGatewayId,IGW:GatewayId}}' --output json
echo "=== Security groups ==="
aws ec2 describe-security-groups --region "$REGION" --filters "Name=vpc-id,Values=$VPC_ID" --query 'SecurityGroups[].{Name:GroupName,ID:GroupId}' --output table
echo "=== Management EC2 ==="
aws ec2 describe-instances --region "$REGION" --filters "Name=vpc-id,Values=$VPC_ID" "Name=private-ip-address,Values=$MGMT_IP" --query 'Reservations[].Instances[].{ID:InstanceId,Type:InstanceType,AMI:ImageId,IP:PrivateIpAddress,State:State.Name}' --output table
echo "=== NAT Gateways ==="
aws ec2 describe-nat-gateways --region "$REGION" --filter "Name=vpc-id,Values=$VPC_ID" --query 'NatGateways[].{ID:NatGatewayId,State:State}' --output table
echo "Audit complete. No changes made."
