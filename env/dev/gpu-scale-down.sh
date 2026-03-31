#!/usr/bin/env bash
set -euo pipefail
 CLUSTER_NAME="gpu-lab-eks"
NODEGROUP_NAME="gpu-lab-gpu-ng"
REGION="us-east-1"
echo "Scaling GPU node group down to zero..."
aws eks update-nodegroup-config \
  --cluster-name "$CLUSTER_NAME" \
  --nodegroup-name "$NODEGROUP_NAME" \
  --region "$REGION" \
  --scaling-config minSize=0,maxSize=1,desiredSize=0
echo "Requested GPU scale-down."
