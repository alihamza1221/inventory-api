#!/bin/bash
# Launches the lab server with the AWS CLI (run in CloudShell).
# Usage: MY_IP=<your address>/32 PUBKEY="<contents of your .pub file>" bash launch.sh
set -euo pipefail
export AWS_PAGER=""

aws ec2 import-key-pair --key-name inventory-lab \
  --public-key-material "$(printf '%s' "$PUBKEY" | base64 -w0)" --query KeyName --output text

VPC=$(aws ec2 describe-vpcs --filters Name=is-default,Values=true --query 'Vpcs[0].VpcId' --output text)
SG=$(aws ec2 create-security-group --group-name inventory-lab-sg --vpc-id "$VPC" \
  --description "Inventory lab - my IP only" --query GroupId --output text)

# 22 = SSH and Ansible, 3000 = app, 8080 = Jenkins; all limited to one address
for PORT in 22 3000 8080; do
  aws ec2 authorize-security-group-ingress --group-id "$SG" --protocol tcp --port "$PORT" \
    --cidr "$MY_IP" --query Return --output text
done

AMI=$(aws ssm get-parameter --query Parameter.Value --output text \
  --name /aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64)

ID=$(aws ec2 run-instances --client-token inventory-lab-1 --count 1 \
  --image-id "$AMI" --instance-type t3.small --key-name inventory-lab --security-group-ids "$SG" \
  --credit-specification CpuCredits=standard --metadata-options HttpTokens=required \
  --block-device-mappings 'DeviceName=/dev/xvda,Ebs={VolumeSize=16,VolumeType=gp3,DeleteOnTermination=true}' \
  --tag-specifications 'ResourceType=instance,Tags=[{Key=Name,Value=inventory-lab}]' \
  --query 'Instances[0].InstanceId' --output text)

aws ec2 wait instance-running --instance-ids "$ID"
aws ec2 describe-instances --instance-ids "$ID" --output text \
  --query 'Reservations[0].Instances[0].[InstanceId,InstanceType,State.Name,PublicIpAddress]'
echo LAUNCH-DONE
