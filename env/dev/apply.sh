#!/bin/bash
# ─── Production-ready three-phase apply ─────────────────────────────────────────
# Phase 1 — AWS infra only   (VPC, IAM, SGs, EKS, OIDC)
# Phase 2 — Helm addons only (ALB Controller + GPU Operator — webhook must be ready)
# Phase 3 — Full apply       (Monitoring, CNI, CloudWatch, Ingress)
#
# Usage:
#   bash apply.sh             # fresh deploy or idempotent re-apply
#   bash apply.sh destroy     # safe destroy with state cleanup
# ────────────────────────────────────────────────────────────────────────────────

set -euo pipefail
cd "$(dirname "$0")"

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; BLUE='\033[0;34m'; NC='\033[0m'
info()    { echo -e "${BLUE}[INFO]${NC}  $*"; }
success() { echo -e "${GREEN}[OK]${NC}    $*"; }
warn()    { echo -e "${YELLOW}[WARN]${NC}  $*"; }
error()   { echo -e "${RED}[ERROR]${NC} $*"; exit 1; }

# ─── Destroy mode ───────────────────────────────────────────────────────────────
if [[ "${1:-}" == "destroy" ]]; then
  exec bash "$(dirname "$0")/destroy.sh"
fi

# ─── Apply mode ─────────────────────────────────────────────────────────────────
info "Initializing Terraform..."
terraform init -upgrade -reconfigure

echo ""
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${BLUE}  Phase 1 — Infrastructure (VPC, IAM, SGs, EKS, OIDC) ${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
terraform apply -auto-approve \
  -target=module.vpc \
  -target=module.security_groups \
  -target=aws_security_group_rule.alb_to_nodes \
  -target=module.role \
  -target=module.eks \
  -target=data.tls_certificate.eks_oidc \
  -target=aws_iam_openid_connect_provider.eks_oidc \
  -target=module.role_alb \
  -target=time_sleep.cluster_ready
success "Phase 1 complete."

echo ""
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${BLUE}  Phase 2 — Helm Addons (ALB Controller + GPU Operator) ${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
terraform apply -auto-approve \
  -target=module.helm_addons \
  -target=module.ebs_csi
success "Phase 2 complete."

echo ""
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${BLUE}  Phase 3 — Full apply (Monitoring, CNI, CloudWatch, Ingress) ${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
terraform apply -auto-approve
success "Phase 3 complete."

echo ""
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}  ✅  Deploy complete!                                        ${NC}"
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""
info "Connect:  aws eks update-kubeconfig --name \$(terraform output -raw eks_cluster_name) --region us-east-1"
info "Grafana:  \$(terraform output -raw grafana_url)"
echo ""
terraform output
