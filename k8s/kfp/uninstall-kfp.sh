#!/usr/bin/env bash
set -euo pipefail

KFP_VERSION="${KFP_VERSION:-2.2.0}"
KFP_NS="${KFP_NS:-kubeflow}"

kubectl delete -k "github.com/kubeflow/pipelines/manifests/kustomize/env/platform-agnostic?ref=${KFP_VERSION}" --ignore-not-found=true || true
kubectl delete -k "github.com/kubeflow/pipelines/manifests/kustomize/cluster-scoped-resources?ref=${KFP_VERSION}" --ignore-not-found=true || true
kubectl delete namespace "$KFP_NS" --ignore-not-found=true --wait=false || true

echo "KFP uninstall requested"

