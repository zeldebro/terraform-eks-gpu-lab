#!/usr/bin/env bash
set -euo pipefail

KFP_VERSION="${KFP_VERSION:-2.2.0}"
KFP_NS="${KFP_NS:-kubeflow}"

kubectl create namespace "$KFP_NS" --dry-run=client -o yaml | kubectl apply -f -

kubectl apply -k "github.com/kubeflow/pipelines/manifests/kustomize/cluster-scoped-resources?ref=${KFP_VERSION}"
kubectl wait --for=condition=established --timeout=180s crd/applications.app.k8s.io || true
kubectl apply -k "github.com/kubeflow/pipelines/manifests/kustomize/env/platform-agnostic?ref=${KFP_VERSION}"

for deploy in $(kubectl -n "$KFP_NS" get deploy -o name); do
  kubectl -n "$KFP_NS" patch "$deploy" --type merge -p '{"spec":{"template":{"spec":{"nodeSelector":{"role":"cpu"}}}}}' >/dev/null || true
done

kubectl -n "$KFP_NS" rollout status deploy/ml-pipeline --timeout=300s
kubectl -n "$KFP_NS" rollout status deploy/ml-pipeline-ui --timeout=300s

echo "KFP installed in namespace: $KFP_NS"
echo "Suggested access: kubectl -n $KFP_NS port-forward svc/ml-pipeline-ui 8080:80"

