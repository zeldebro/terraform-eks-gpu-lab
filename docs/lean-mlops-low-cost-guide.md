# Lean, Low-Cost EKS + GPU Lab Guide

This guide matches the Terraform code in `env/dev` and keeps AWS cost low while
providing a production-quality learning experience for NVIDIA AI Infrastructure
certification prep.

## What This Lab Provides

- EKS cluster with separate CPU and GPU node groups
- GPU node group **disabled by default** — zero GPU cost when idle
- CPU nodes on **SPOT** pricing — 60–70% cheaper than On-Demand
- Prometheus + Grafana monitoring stack
- NVIDIA GPU Operator with DCGM Exporter
- Shared ALB for service exposure
- Cost optimization alerts built in

---

## Terraform Deployment

```bash
cd env/dev
terraform init
terraform plan -var-file=terraform.tfvars
terraform apply -var-file=terraform.tfvars -auto-approve
```

Or use the three-phase apply script (handles dependency ordering):

```bash
cd env/dev
bash apply.sh
```

---

## GPU On-Demand Operating Model

This is the recommended pattern to minimize GPU cost:

1. Keep `enable_gpu_node_group = false` in `terraform.tfvars` most of the time.
2. When GPU work is needed, edit `terraform.tfvars`:
   ```hcl
   enable_gpu_node_group = true
   enable_gpu_operator   = true
   gpu_desired_size      = 1
   ```
3. Apply: `terraform apply -var-file=terraform.tfvars -auto-approve`
4. Run your GPU jobs.
5. Scale back and apply again:
   ```hcl
   enable_gpu_node_group = false
   enable_gpu_operator   = false
   ```

---

## Quick GPU Scale Up / Down (No Terraform)

For fast GPU toggling without a full `terraform apply`:

```bash
# Scale up to 1 GPU node
cd env/dev && bash gpu-scale-up.sh

# Scale down to 0 GPU nodes
cd env/dev && bash gpu-scale-down.sh
```

---

## Workload Scheduling

CPU/platform workloads target nodes labeled:

```text
role=cpu
```

GPU jobs target nodes labeled:

```text
role=gpu
accelerator=nvidia
```

Example jobs are provided:

```bash
# CPU job
kubectl apply -f k8s/jobs/cpu-job.yaml
kubectl logs job/cpu-ml-job --follow

# GPU job (requires GPU node group enabled)
kubectl apply -f k8s/jobs/gpu-job.yaml
kubectl logs job/gpu-short-job --follow
```

---

## Prometheus Cost Alerts

Install the bundled cost-optimization alerts:

```bash
kubectl apply -f k8s/monitoring/cost-optimization-alerts.yaml
```

Included alerts:

| Alert | Trigger | Purpose |
|---|---|---|
| `IdleGpuDetected` | GPU utilization < 5% for 30m | Avoid paying for idle GPUs |
| `UnusedRunningPod` | Pod CPU usage ≈ 0 for 45m | Identify forgotten workloads |

---

## Schedule-Based Shutdown (Optional)

Save money during non-business hours:

```bash
# Scale CPU nodes to zero at night
aws eks update-nodegroup-config \
  --cluster-name $(terraform output -raw eks_cluster_name) \
  --nodegroup-name $(terraform output -raw eks_cpu_node_group_name) \
  --scaling-config minSize=0,maxSize=3,desiredSize=0 \
  --region us-east-1

# Restore in the morning
aws eks update-nodegroup-config \
  --cluster-name $(terraform output -raw eks_cluster_name) \
  --nodegroup-name $(terraform output -raw eks_cpu_node_group_name) \
  --scaling-config minSize=1,maxSize=3,desiredSize=2 \
  --region us-east-1
```

Automate with AWS EventBridge Scheduler or a CI job.

---

## Optional: Lightweight ML Pipelines

For ML experimentation, a lightweight KFP standalone setup is included:

```bash
# Install Kubeflow Pipelines
cd k8s/kfp && bash install-kfp.sh
kubectl -n kubeflow port-forward svc/ml-pipeline-ui 8080:80
# Open: http://localhost:8080

# Install Jupyter Notebook
kubectl apply -f k8s/kfp/jupyter-notebook.yaml
kubectl -n ml-notebook port-forward svc/jupyter-notebook 8888:80
# Open: http://localhost:8888/notebook

# Uninstall
cd k8s/kfp && bash uninstall-kfp.sh
kubectl delete -f k8s/kfp/jupyter-notebook.yaml --ignore-not-found=true
```

---

## Cost Optimization Checklist

- [x] CPU nodes on SPOT pricing
- [x] GPU node group disabled by default
- [x] GPU nodes on SPOT when enabled
- [x] 20–30 GiB minimal disk sizes
- [x] Shared ALB for all services
- [x] CloudWatch disabled by default
- [x] Prometheus retention set to 24h
- [x] Monitoring pinned to CPU nodes
- [x] GPU workloads modeled as short-lived Jobs
- [x] No hardcoded AWS account IDs

---

## Recommended Defaults

### Lowest-Cost Always-On

```hcl
enable_gpu_node_group = false
enable_gpu_operator   = false
enable_cloudwatch     = false
cpu_instance_types    = ["t3.medium"]
cpu_desired_size      = 2
cpu_min_size          = 1
cpu_max_size          = 3
```

### GPU Burst Mode

```hcl
enable_gpu_node_group = true
enable_gpu_operator   = true
gpu_instance_types    = ["g4dn.xlarge"]
gpu_desired_size      = 1
gpu_min_size          = 0
gpu_max_size          = 1
```

Apply, run GPU jobs, then revert to lowest-cost mode.
