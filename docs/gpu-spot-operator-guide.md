# GPU SPOT + NVIDIA GPU Operator Guide

This guide explains how the NVIDIA GPU Operator works in this EKS lab and how to
use SPOT GPU instances for maximum cost savings during certification practice.

## Terraform GPU Node Group Settings

The GPU settings in `env/dev/terraform.tfvars`:

```hcl
enable_gpu_node_group = true    # toggle to enable/disable GPU nodes

gpu_node_group_name = "gpu-lab-gpu-ng"
gpu_instance_types  = ["g4dn.xlarge"]   # 1x NVIDIA T4 (16 GB), ~$0.16/hr SPOT
gpu_ami_type        = "AL2023_x86_64_NVIDIA"
gpu_capacity_type   = "SPOT"
gpu_disk_size       = 30
gpu_desired_size    = 1
gpu_min_size        = 0
gpu_max_size        = 1

enable_gpu_operator                = true
gpu_operator_namespace             = "gpu-operator"
gpu_operator_helm_version          = "24.9.2"
gpu_operator_enable_dcgm_exporter  = true    # GPU metrics → Prometheus
gpu_operator_enable_toolkit        = true    # containerd NVIDIA runtime
gpu_operator_enable_mig_manager    = false   # T4 does not support MIG
```

The EKS module labels GPU nodes with:

```text
accelerator=nvidia
role=gpu
```

---

## Apply the Terraform Changes

```bash
cd env/dev
terraform init
terraform plan -var-file=terraform.tfvars
terraform apply -var-file=terraform.tfvars -auto-approve
```

---

## What the GPU Operator Installs

The NVIDIA GPU Operator deploys these components as DaemonSets on GPU nodes:

| Component | Purpose |
|---|---|
| `nvidia-driver-daemonset` | Installs/manages NVIDIA driver |
| `nvidia-container-toolkit` | Configures containerd NVIDIA runtime |
| `nvidia-device-plugin` | Registers `nvidia.com/gpu` resource |
| `nvidia-dcgm-exporter` | GPU metrics for Prometheus scraping |
| `gpu-feature-discovery` | Labels nodes with GPU hardware info |
| `nvidia-operator-validator` | Validates entire GPU software stack |

---

## Equivalent Helm Command (Manual Install)

If you prefer to install the GPU Operator manually:

```bash
helm repo add nvidia https://helm.ngc.nvidia.com/nvidia
helm repo update
helm upgrade --install gpu-operator nvidia/gpu-operator \
  --namespace gpu-operator \
  --create-namespace \
  --version 24.9.2 \
  --set driver.enabled=true \
  --set toolkit.enabled=true \
  --set devicePlugin.enabled=true \
  --set dcgmExporter.enabled=true \
  --set dcgmExporter.serviceMonitor.enabled=true \
  --set migManager.enabled=false \
  --set operator.defaultRuntime=containerd
```

---

## Run a GPU Test Job

```bash
kubectl apply -f k8s/jobs/gpu-job.yaml
kubectl logs job/gpu-short-job --follow
```

---

## Verify GPU Availability

### Check GPU Nodes

```bash
kubectl get nodes -L accelerator -L role
kubectl describe node -l role=gpu | grep -A5 "nvidia.com/gpu"
```

### Check GPU Operator Pods

```bash
kubectl get pods -n gpu-operator -o wide
```

### Run nvidia-smi

```bash
# Find the driver pod
kubectl -n gpu-operator get pods -o name | grep driver

# Execute nvidia-smi
kubectl -n gpu-operator exec -it <driver-pod-name> -- nvidia-smi
```

### Check DCGM Metrics

```bash
kubectl port-forward -n gpu-operator svc/nvidia-dcgm-exporter 9400:9400 &
curl -s http://localhost:9400/metrics | grep DCGM_FI_DEV_GPU_UTIL
```

---

## Scale GPU Nodes

### Scale Up (Quick — No Terraform)

```bash
cd env/dev && bash gpu-scale-up.sh
```

### Scale Down (Save Money)

```bash
cd env/dev && bash gpu-scale-down.sh
```

---

## Cost Guidance

- Keep `gpu_min_size = 0` — GPU nodes only run when you need them
- Run GPU workloads as `Job`, not long-running Deployments
- Scale the GPU node group to zero after jobs complete
- Use `g4dn.xlarge` SPOT — cheapest practical NVIDIA GPU on AWS (~$0.16/hr)
- For certification study, enable GPU only during active lab sessions
