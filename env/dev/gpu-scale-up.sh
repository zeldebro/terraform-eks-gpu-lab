#!/usr/bin/env bash
set -euo pipefail

CLUSTER_NAME="gpu-lab-eks"
NODEGROUP_NAME="gpu-lab-gpu-ng"
REGION="us-east-1"

echo "Scaling GPU node group up to 1 SPOT node..."
aws eks update-nodegroup-config \
  --cluster-name "$CLUSTER_NAME" \
  --nodegroup-name "$NODEGROUP_NAME" \
  --region "$REGION" \
  --scaling-config minSize=0,maxSize=1,desiredSize=1

echo "Requested GPU scale-up. Check status with:"
echo "aws eks describe-nodegroup --cluster-name $CLUSTER_NAME --nodegroup-name $NODEGROUP_NAME --region $REGION --query 'nodegroup.{status:status,desired:scalingConfig.desiredSize}'"

