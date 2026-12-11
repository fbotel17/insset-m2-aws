#!/usr/bin/env bash

set -e

######################################################################
# Variable definition
######################################################################

export AWS_REGION="us-east-1"

######################################################################
# Get the AMI_ID
######################################################################

echo "Getting AMI Id..."

# TODO

EC2_AMI_ID=$(aws ec2 describe-images --owners 099720109477 --include-deprecated \
  --filters "Name=name,Values=ubuntu/images/hvm-ssd/ubuntu-xenial-16.04-amd64-server-*" \
  --query "sort_by(Images, &CreationDate)[-1].ImageId" --output text)

echo "Got AMI Id: ${EC2_AMI_ID}"

######################################################################
# Get the VPC Id
######################################################################

echo "Getting VPC Id..."

### TODO

EC2_VPC_ID=$(aws ec2 describe-vpcs --filters "Name=is-default,Values=true" \
  --query "Vpcs[0].VpcId" --output text)

echo "Got VPC Id: ${EC2_VPC_ID}"

######################################################################
# Get the Subnet Id within the VPC
######################################################################

echo "Getting Subnet Id..."

### TODO

EC2_SUBNET_ID=$(aws ec2 describe-subnets \
  --filters "Name=vpc-id,Values=${EC2_VPC_ID}" "Name=availability-zone,Values=us-east-1b" \
  --query "Subnets[0].SubnetId" --output text)

echo "Got Subnet Id: ${EC2_SUBNET_ID}"

######################################################################
# Get the Security groups Id
######################################################################

echo "Getting Security Group Id..."

### TODO

EC2_SG_ID=$(aws ec2 describe-security-groups --filters "Name=group-name,Values=ops" \
  --query "SecurityGroups[0].GroupId" --output text)

# Create the "ops" group if it does not exist
if [ "${EC2_SG_ID}" = "None" ]; then
  EC2_SG_ID=$(aws ec2 create-security-group --group-name ops --description "SSH" \
    --vpc-id "${EC2_VPC_ID}" --query "GroupId" --output text)
  aws ec2 authorize-security-group-ingress --group-id "${EC2_SG_ID}" \
    --protocol tcp --port 22 --cidr "$(curl -s https://checkip.amazonaws.com)/32"
fi

echo "Got Security Group Id: ${EC2_SG_ID}"

######################################################################
### Provision EC2 Server
######################################################################

echo "Provisioning EC2 instance..."

### TODO

EC2_PROVISION=$(aws ec2 run-instances \
  --image-id "${EC2_AMI_ID}" \
  --instance-type t2.micro \
  --key-name vockey \
  --subnet-id "${EC2_SUBNET_ID}" \
  --security-group-ids "${EC2_SG_ID}" \
  --block-device-mappings "DeviceName=/dev/sda1,Ebs={VolumeSize=20}" \
  --tag-specifications "ResourceType=instance,Tags=[{Key=Name,Value=tp-awscli},{Key=Environment,Value=lab}]" \
  --query "Instances[0].InstanceId" --output text)

echo "Ec2 Instance ready, here are the details:"
echo ${EC2_PROVISION}
