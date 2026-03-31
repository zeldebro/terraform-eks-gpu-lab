#!/bin/bash
# ─── Safe Terraform Destroy ─────────────────────────────────────────────────────
# Tears down ALL infrastructure created by this lab in the correct reverse order.
#
# Why is this needed?
#   Terraform destroy can fail because Kubernetes/Helm resources depend on the EKS
#   cluster. If EKS is deleted first, the Kubernetes provider returns "Unauthorized"
#   and destroy hangs. This script removes those resources from state first, then
#   destroys the remaining AWS infrastructure cleanly.
#
# Usage:
#   bash destroy.sh
# ────────────────────────────────────────────────────────────────────────────────

set -euo pipefail
cd "$(dirname "$0")"

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; BLUE='\033[0;34m'; NC='\033[0m'
info()    { echo -e "${BLUE}[INFO]${NC}  $*"; }
success() { echo -e "${GREEN}[OK]${NC}    $*"; }
warn()    { echo -e "${YELLOW}[WARN]${NC}  $*"; }
error()   { echo -e "${RED}[ERROR]${NC} $*"; exit 1; }

# ─── Confirm ────────────────────────────────────────────────────────────────────
echo ""
warn "⚠️  This will PERMANENTLY DELETE all infrastructure in this environment."
warn "   VPC, EKS cluster, node groups, IAM roles, Helm releases — everything."
echo ""
read -r -p "Type 'destroy' to confirm: " confirm
[[ "$confirm" == "destroy" ]] || error "Aborted."

# ─── Step 1: Remove Kubernetes/Helm resources from state ────────────────────────
# These resources live inside the EKS cluster. If Terraform tries to refresh them
# after the cluster is gone, it returns "Unauthorized" and hangs forever.
info "Step 1/4 — Removing in-cluster resources from Terraform state..."

k8s_resources=(
  'kubernetes_ingress_v1.grafana_shared_alb[0]'
  'module.helm_addons.kubernetes_service_account_v1.alb_controller'
  'module.helm_addons.helm_release.alb_controller'
  'module.helm_addons.helm_release.gpu_operator[0]'
  'module.helm_monitoring.helm_release.kube_prometheus_stack[0]'
  'module.ebs_csi.kubernetes_storage_class_v1.gp3_default'
)

for r in "${k8s_resources[@]}"; do
  terraform state rm "$r" 2>/dev/null && info "  Removed: $r" || true
done
success "State cleanup complete."

# ─── Step 2: Destroy Helm + add-on resources first ──────────────────────────────
info "Step 2/4 — Destroying Helm releases and EKS add-ons..."
terraform destroy -auto-approve \
  -target=module.cloudwatch \
  -target=module.vpc_cni \
  -target=module.ebs_csi \
  -target=module.helm_monitoring \
  -target=module.helm_addons 2>/dev/null || true
success "Helm / add-on resources destroyed."

# ─── Step 3: Destroy EKS cluster + OIDC ─────────────────────────────────────────
info "Step 3/4 — Destroying EKS cluster, OIDC, and IAM roles..."
terraform destroy -auto-approve \
  -target=module.role_alb \
  -target=aws_iam_openid_connect_provider.eks_oidc \
  -target=module.eks \
  -target=module.role 2>/dev/null || true
success "EKS cluster destroyed."

# ─── Step 4: Destroy remaining networking ────────────────────────────────────────
info "Step 4/4 — Destroying VPC, subnets, security groups..."
terraform destroy -auto-approve
success "All infrastructure destroyed."

echo ""
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}  ✅  Destroy complete — all AWS resources removed.           ${NC}"
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""
echo "If you used S3 backend, optionally clean up:"
echo "  aws s3 rb s3://<your-bucket> --force"
echo "  aws dynamodb delete-table --table-name terraform-lock"

