<p align="center">
  <img src="assets/logo.svg" alt="NVIDIA GPU Lab Logo" width="320" />
</p>

<h1 align="center">🧪 nvidia-gpu-infra-lab</h1>
<h3 align="center">Hands-On Lab for the NVIDIA-Certified Professional: AI Infrastructure Exam</h3>

<p align="center">
  <img alt="NVIDIA GPU" src="https://img.shields.io/badge/NVIDIA%20GPU-76B900?style=for-the-badge&logo=nvidia&logoColor=white" />
  <img alt="Amazon EKS" src="https://img.shields.io/badge/Amazon%20EKS-FF9900?style=for-the-badge&logo=amazoneks&logoColor=white" />
  <img alt="Terraform" src="https://img.shields.io/badge/Terraform-7B42BC?style=for-the-badge&logo=terraform&logoColor=white" />
  <img alt="Kubernetes" src="https://img.shields.io/badge/Kubernetes-326CE5?style=for-the-badge&logo=kubernetes&logoColor=white" />
</p>

<p align="center">
  <img alt="Prometheus" src="https://img.shields.io/badge/Prometheus-E6522C?style=flat-square&logo=prometheus&logoColor=white" />
  <img alt="Grafana" src="https://img.shields.io/badge/Grafana-F46800?style=flat-square&logo=grafana&logoColor=white" />
  <img alt="Helm" src="https://img.shields.io/badge/Helm-0F1689?style=flat-square&logo=helm&logoColor=white" />
  <img alt="AWS" src="https://img.shields.io/badge/AWS-232F3E?style=flat-square&logo=amazonaws&logoColor=FF9900" />
  <img alt="Docker" src="https://img.shields.io/badge/Docker-2496ED?style=flat-square&logo=docker&logoColor=white" />
</p>

---

## 📌 What is this?

A **cost-optimized, production-style Terraform lab** that deploys a GPU-capable EKS cluster on AWS.
It is purpose-built to practice every domain tested in the
**[NVIDIA-Certified Professional: AI Infrastructure](https://www.nvidia.com/en-us/training/certification/)** exam,
while also teaching **Terraform** and **Amazon EKS** end-to-end.

> **No hardcoded AWS account IDs.** Clone → set your variables → `terraform apply` in any AWS account.

---

## 🎯 NVIDIA Certification Exam — Domain Mapping

The exam covers **five domains**. This lab gives you hands-on practice for each one.

| # | Exam Domain | What You Practice Here |
|---|---|---|
| **1** | **GPU Hardware & Architecture** | Deploy `g4dn.xlarge` (NVIDIA T4 — Turing), inspect GPU via `nvidia-smi`, understand CUDA cores vs Tensor cores |
| **2** | **GPU Software & Drivers** | NVIDIA GPU Operator installs driver, container toolkit, device plugin automatically on EKS nodes |
| **3** | **GPU in Containers & Kubernetes** | `nvidia.com/gpu` resource requests, device plugin, containerd runtime hook, nodeSelector + tolerations |
| **4** | **GPU Monitoring & Management** | DCGM Exporter → Prometheus → Grafana pipeline, `nvidia-smi` deep-dive, idle-GPU alerts |
| **5** | **Multi-Instance GPU (MIG)** | MIG Manager toggle (disabled for T4; enable on A100/H100 instances to practice partitioning) |

---

## 🏗️ Architecture

```text
┌─────────────────────────────────────────────────────────────────┐
│                        AWS VPC (10.0.0.0/16)                    │
│                                                                 │
│  ┌──────────────┐  ┌──────────────┐                             │
│  │  Public Sub-A │  │  Public Sub-B │  ← ALB, NAT GW, IGW      │
│  └──────────────┘  └──────────────┘                             │
│  ┌──────────────┐  ┌──────────────┐                             │
│  │ Private Sub-A │  │ Private Sub-B │  ← EKS Worker Nodes       │
│  └──────────────┘  └──────────────┘                             │
│                                                                 │
│  ┌─────────────────────────────────────────────────────────┐    │
│  │                   Amazon EKS Cluster                     │    │
│  │                                                         │    │
│  │  ┌─────────────────────┐  ┌──────────────────────────┐  │    │
│  │  │  CPU Node Group      │  │  GPU Node Group (opt.)   │  │    │
│  │  │  t3.medium × 2 SPOT  │  │  g4dn.xlarge × 0-1 SPOT │  │    │
│  │  │  role=cpu             │  │  role=gpu                │  │    │
│  │  │                       │  │  accelerator=nvidia      │  │    │
│  │  └─────────────────────┘  └──────────────────────────┘  │    │
│  │                                                         │    │
│  │  Platform Add-ons:                                      │    │
│  │  • AWS LB Controller    • VPC CNI (prefix delegation)   │    │
│  │  • EBS CSI Driver       • NVIDIA GPU Operator           │    │
│  │  • Prometheus + Grafana • DCGM Exporter                 │    │
│  └─────────────────────────────────────────────────────────┘    │
│                                                                 │
│  ┌────────────────────────────────────────────┐                 │
│  │  Shared ALB (internet-facing)               │                │
│  │   /grafana  → Grafana service               │                │
│  └────────────────────────────────────────────┘                 │
│                                                                 │
│  ┌────────────────────────────────────────────┐                 │
│  │  S3 Backend + DynamoDB Lock (optional)      │                │
│  │   terraform.tfstate → s3://your-bucket      │                │
│  └────────────────────────────────────────────┘                 │
└─────────────────────────────────────────────────────────────────┘
```

---

## 📁 Repository Structure

```text
nvidia-gpu-infra-lab/
├── README.md                        ← You are here
├── LICENSE                          ← MIT License
├── CONTRIBUTING.md                  ← How to contribute
├── .gitignore
├── assets/
│   └── logo.svg
├── docs/
│   ├── gpu-spot-operator-guide.md   ← GPU Operator deep-dive
│   └── lean-mlops-low-cost-guide.md ← Cost optimization playbook
├── env/
│   └── dev/
│       ├── backend.tf               ← S3 + DynamoDB state lock (optional)
│       ├── main.tf                  ← Root module wiring
│       ├── variables.tf             ← All input variable definitions
│       ├── terraform.tfvars         ← Lab-specific values (edit this)
│       ├── outputs.tf               ← Useful outputs (URLs, ARNs)
│       ├── apply.sh                 ← Three-phase deploy script
│       ├── destroy.sh               ← Safe reverse-order teardown
│       ├── gpu-scale-up.sh          ← Quick GPU scale-up (no Terraform)
│       └── gpu-scale-down.sh        ← Quick GPU scale-down
├── modules/
│   ├── vpc/                         ← VPC, subnets, IGW, NAT, route tables
│   ├── security_groups/             ← Reusable SG module
│   ├── role/                        ← IAM roles (cluster, node, ALB IRSA)
│   ├── eks/                         ← EKS cluster + CPU/GPU node groups
│   ├── ebs_csi/                     ← EBS CSI driver + gp3 StorageClass
│   ├── vpc_cni/                     ← VPC CNI add-on (prefix delegation)
│   ├── helm_addons/                 ← ALB Controller + NVIDIA GPU Operator
│   ├── helm_monitoring/             ← Prometheus + Grafana
│   └── cloudwatch/                  ← Container Insights (optional)
└── k8s/
    ├── jobs/
    │   ├── gpu-job.yaml             ← NVIDIA CUDA test job
    │   └── cpu-job.yaml             ← CPU baseline job
    ├── monitoring/
    │   └── cost-optimization-alerts.yaml
    └── kfp/                         ← Optional: lightweight ML Pipelines
        ├── install-kfp.sh
        ├── jupyter-notebook.yaml
        ├── shared-alb-ingress.yaml
        └── uninstall-kfp.sh
```

---

## 💰 Cost Optimization Strategy

This lab is designed to **cost under $5/day** in lowest-cost mode.

| Resource | Strategy | Estimated Cost |
|---|---|---|
| EKS Control Plane | Always-on (required) | ~$2.40/day |
| CPU Nodes (2× t3.medium SPOT) | SPOT pricing | ~$1.00/day |
| GPU Node (g4dn.xlarge SPOT) | **Disabled by default**, scale to 1 when needed | ~$3.84/day (only when on) |
| NAT Gateway | Single AZ | ~$1.08/day |
| ALB | Shared across services | ~$0.54/day |
| EBS (gp3) | 20–30 GB, minimal | ~$0.10/day |
| CloudWatch | **Disabled by default** | $0.00 |
| Route53 | **Disabled** | $0.00 |

### 💡 Cost-Saving Tips

```text
✅  GPU node group disabled by default — enable only during GPU labs
✅  CPU nodes use SPOT pricing (60–70% cheaper than On-Demand)
✅  GPU nodes use SPOT pricing (up to 70% cheaper)
✅  CloudWatch disabled — Prometheus handles monitoring
✅  Single shared ALB for all services
✅  20 GB minimal disk sizes
✅  Prometheus retention set to 24h
✅  Scale GPU to zero after each lab session
```

---

## 🔐 Remote State & Locking (backend.tf)

Production Terraform always uses remote state with locking. The lab includes `env/dev/backend.tf`.

### Step 1 — Create S3 Bucket and DynamoDB Table

```bash
# Create S3 bucket for state
aws s3api create-bucket \
  --bucket nvidia-cert-lab-tfstate \
  --region us-east-1

# Enable versioning (protects against accidental state corruption)
aws s3api put-bucket-versioning \
  --bucket nvidia-cert-lab-tfstate \
  --versioning-configuration Status=Enabled

# Create DynamoDB table for state locking
aws dynamodb create-table \
  --table-name terraform-lock \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST \
  --region us-east-1
```

### Step 2 — Uncomment the backend block in `env/dev/backend.tf`

```hcl
terraform {
  backend "s3" {
    bucket         = "nvidia-cert-lab-tfstate"
    key            = "env/dev/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "terraform-lock"
    encrypt        = true
  }
}
```

### Step 3 — Migrate state

```bash
cd env/dev
terraform init -migrate-state
```

> **Why?** Without a lock file, two engineers running `terraform apply` simultaneously can corrupt state.
> DynamoDB provides distributed locking. S3 versioning provides rollback if state is damaged.

---

## 🚀 Quick Start — End-to-End Deployment

### Prerequisites

| Tool | Version | Install |
|---|---|---|
| Terraform | ≥ 1.5 | `brew install terraform` |
| AWS CLI | v2 | `brew install awscli` |
| kubectl | ≥ 1.28 | `brew install kubectl` |
| Helm | ≥ 3.14 | `brew install helm` |

```bash
# Verify AWS credentials
aws sts get-caller-identity
```

### Step 0 — Create ALB Controller IAM Policy (Optional — For Tighter Permissions)

By default, the lab uses the AWS-managed `ElasticLoadBalancingFullAccess` policy.
For production-grade least-privilege, create a custom policy instead:

```bash
# Download the official least-privilege policy document
curl -o iam_policy.json \
  https://raw.githubusercontent.com/kubernetes-sigs/aws-load-balancer-controller/main/docs/install/iam_policy.json

# Create the policy in your account
aws iam create-policy \
  --policy-name AWSLoadBalancerControllerIAMPolicy \
  --policy-document file://iam_policy.json

# Then set it in terraform.tfvars:
#   alb_controller_policy_arn = "arn:aws:iam::<YOUR_ACCOUNT_ID>:policy/AWSLoadBalancerControllerIAMPolicy"
```

### Step 1 — Deploy Base Infrastructure (CPU only, lowest cost)

```bash
cd env/dev
terraform init
terraform plan -var-file=terraform.tfvars
terraform apply -var-file=terraform.tfvars -auto-approve
```

This creates: VPC → Subnets → IAM Roles → EKS Cluster → CPU Nodes → ALB Controller → Prometheus + Grafana → EBS CSI → VPC CNI.

### Step 2 — Connect to the Cluster

```bash
aws eks update-kubeconfig \
  --name $(cd env/dev && terraform output -raw eks_cluster_name) \
  --region us-east-1
kubectl get nodes
```

### Step 3 — Access Grafana

```bash
# Get ALB hostname from Terraform output
terraform output grafana_url

# Or check directly
kubectl get ingress -n monitoring
```

### Step 4 — Enable GPU Node (when ready for GPU labs)

Edit `terraform.tfvars`:

```hcl
enable_gpu_node_group = true
enable_gpu_operator   = true
gpu_desired_size      = 1
```

```bash
terraform apply -var-file=terraform.tfvars -auto-approve
```

### Step 5 — Verify GPU is Available

```bash
# Check GPU node joined
kubectl get nodes -L accelerator -L role

# Verify nvidia.com/gpu resource
kubectl describe node -l role=gpu | grep -A5 "nvidia.com/gpu"

# Check GPU Operator pods
kubectl get pods -n gpu-operator

# Run nvidia-smi from the driver pod
kubectl -n gpu-operator get pods -o name | grep driver
kubectl -n gpu-operator exec -it <driver-pod> -- nvidia-smi
```

### Step 6 — Run a GPU Test Job

```bash
kubectl apply -f k8s/jobs/gpu-job.yaml
kubectl logs job/gpu-short-job --follow
```

Expected output:
```text
+-----------------------------------------------------------------------------------------+
| NVIDIA-SMI 550.xx.xx    Driver Version: 550.xx.xx    CUDA Version: 12.4     |
|    GPU Name         Persistence-M | Bus-Id        Disp.A | Volatile Uncorr. ECC |
|    Tesla T4         On            | 00000000:00:1E.0 Off |                    0 |
+-----------------------------------------------------------------------------------------+
run your short-lived training or inference here
```

### Step 7 — Scale GPU Back to Zero (save money)

```hcl
enable_gpu_node_group = false
enable_gpu_operator   = false
```

```bash
terraform apply -var-file=terraform.tfvars -auto-approve
```

### Step 8 — Destroy Everything

```bash
terraform destroy -var-file=terraform.tfvars -auto-approve
```

---

## 🎓 Lab Exercises — NVIDIA Exam Prep

### Lab 1: GPU Hardware Inspection (Domain 1)

```bash
# SSH into GPU node via SSM (no SSH key needed)
aws ssm start-session --target <instance-id>

# Inspect GPU hardware
nvidia-smi
nvidia-smi -q                          # Full GPU query
nvidia-smi --query-gpu=name,memory.total,driver_version,pci.bus_id --format=csv
nvidia-smi topo -m                     # GPU topology (multi-GPU systems)
lspci | grep -i nvidia                 # PCI device listing
```

**Key concepts to study:**
- CUDA cores vs Tensor cores
- GPU memory (HBM2 vs GDDR6)
- PCIe Gen3/Gen4 bandwidth
- NVLink (multi-GPU interconnect)
- T4 = Turing architecture, 16 GB GDDR6, 2560 CUDA cores

### Lab 2: NVIDIA GPU Operator Deep-Dive (Domain 2)

```bash
# See all GPU Operator components
kubectl get pods -n gpu-operator -o wide

# Key components deployed by the operator:
#   nvidia-driver-daemonset-*         ← Installs/manages NVIDIA driver on each GPU node
#   nvidia-container-toolkit-*        ← Configures containerd to use NVIDIA runtime
#   nvidia-device-plugin-*            ← Registers nvidia.com/gpu resource with kubelet
#   nvidia-dcgm-exporter-*            ← Exposes GPU metrics on :9400/metrics
#   gpu-feature-discovery-*           ← Labels nodes with GPU hardware info (NFD)
#   nvidia-operator-validator-*       ← Validates entire GPU software stack

# Check driver version installed by the operator
kubectl -n gpu-operator logs -l app=nvidia-driver-daemonset --tail=20

# Check device plugin logs
kubectl -n gpu-operator logs -l app=nvidia-device-plugin-daemonset --tail=20

# Inspect NFD labels applied to GPU node
kubectl get node -l role=gpu -o json | jq '.items[].metadata.labels | with_entries(select(.key | startswith("nvidia")))'
```

### Lab 3: GPU Scheduling in Kubernetes (Domain 3)

```bash
# Run GPU job
kubectl apply -f k8s/jobs/gpu-job.yaml

# Observe scheduling
kubectl describe pod -l job-name=gpu-short-job

# Key fields in the pod spec:
#   resources.limits.nvidia.com/gpu: 1     ← Request exactly 1 GPU
#   nodeSelector.role: gpu                 ← Target GPU nodes only
#   nodeSelector.accelerator: nvidia       ← Only NVIDIA GPU nodes
#   tolerations: nvidia.com/gpu            ← Tolerate GPU taint

# Run CPU job for comparison
kubectl apply -f k8s/jobs/cpu-job.yaml
kubectl logs job/cpu-ml-job --follow
```

### Lab 4: GPU Monitoring with DCGM + Prometheus + Grafana (Domain 4)

```bash
# Check DCGM exporter is running
kubectl get pods -n gpu-operator -l app=nvidia-dcgm-exporter

# Query raw GPU metrics
kubectl port-forward -n gpu-operator svc/nvidia-dcgm-exporter 9400:9400 &
curl -s http://localhost:9400/metrics | grep DCGM

# Key metrics:
#   DCGM_FI_DEV_GPU_UTIL         ← GPU utilization %
#   DCGM_FI_DEV_FB_USED          ← GPU framebuffer memory used (MB)
#   DCGM_FI_DEV_FB_FREE          ← GPU framebuffer memory free (MB)
#   DCGM_FI_DEV_GPU_TEMP         ← GPU temperature (°C)
#   DCGM_FI_DEV_POWER_USAGE      ← Power draw (W)
#   DCGM_FI_DEV_SM_CLOCK         ← Streaming multiprocessor clock (MHz)
#   DCGM_FI_DEV_MEM_CLOCK        ← Memory clock (MHz)
#   DCGM_FI_DEV_PCIE_TX_THROUGHPUT  ← PCIe TX bandwidth
#   DCGM_FI_DEV_PCIE_RX_THROUGHPUT  ← PCIe RX bandwidth

# View in Grafana (open the Grafana URL from terraform output)
# Import NVIDIA DCGM dashboard ID: 12239
```

### Lab 5: MIG (Multi-Instance GPU) Concepts (Domain 5)

MIG is supported on **A100** and **H100** GPUs only (not T4).

To practice MIG concepts:

```bash
# Enable MIG in terraform.tfvars:
#   gpu_instance_types = ["p4d.24xlarge"]   ← A100 (expensive!)
#   gpu_operator_enable_mig_manager = true

# MIG partitions a single GPU into isolated instances:
#   A100 80GB → up to 7 MIG instances (1g.10gb each)
#   Each MIG instance has dedicated:
#     - Compute (SM partitions)
#     - Memory (isolated framebuffer)
#     - Memory bandwidth

# Without A100 hardware, study these concepts:
#   - nvidia-smi mig -lgip           (list GPU instance profiles)
#   - nvidia-smi mig -cgi <profile>  (create GPU instance)
#   - nvidia-smi mig -cci            (create compute instance)
```

> **💡 Exam Tip:** You don't need actual A100 hardware. Understand the concepts, CLI commands, and use cases.

---

## 📊 NVIDIA GPU Operator — Component Reference

| Component | What It Does | Exam Relevance |
|---|---|---|
| **nvidia-driver-daemonset** | Installs/updates NVIDIA GPU driver on each node | Domain 2 |
| **nvidia-container-toolkit** | Configures containerd to use `nvidia` runtime | Domain 2, 3 |
| **nvidia-device-plugin** | Registers `nvidia.com/gpu` as schedulable resource | Domain 3 |
| **nvidia-dcgm-exporter** | Exposes GPU telemetry metrics for Prometheus | Domain 4 |
| **gpu-feature-discovery** | Auto-labels nodes with GPU model, driver, CUDA version | Domain 1, 3 |
| **nvidia-mig-manager** | Manages MIG partitions on A100/H100 | Domain 5 |
| **nvidia-operator-validator** | End-to-end validation that GPU stack works | Domain 2 |

---

## 🔧 GPU Instance Types — AWS Reference

| Instance | GPU | GPU Memory | Architecture | CUDA Cores | Tensor Cores | SPOT Cost/hr |
|---|---|---|---|---|---|---|
| **g4dn.xlarge** ✅ | 1× T4 | 16 GB GDDR6 | Turing | 2,560 | 320 | ~$0.16 |
| g5.xlarge | 1× A10G | 24 GB GDDR6 | Ampere | 9,216 | 288 | ~$0.40 |
| p3.2xlarge | 1× V100 | 16 GB HBM2 | Volta | 5,120 | 640 | ~$0.92 |
| p4d.24xlarge | 8× A100 | 320 GB HBM2e | Ampere | 54,912 | 3,456 | ~$9.83 |
| p5.48xlarge | 8× H100 | 640 GB HBM3 | Hopper | — | — | ~$24+ |

> ✅ = Used in this lab. `g4dn.xlarge` is the cheapest practical GPU instance for certification prep.

---

## 🛡️ Terraform State & Lock File

### Why remote state matters

| Without Remote State | With Remote State (S3 + DynamoDB) |
|---|---|
| State stored locally in `terraform.tfstate` | State stored in encrypted S3 bucket |
| No locking — concurrent applies corrupt state | DynamoDB provides distributed locking |
| No versioning — accidental delete loses everything | S3 versioning allows rollback |
| Single-machine only | Team-friendly, CI/CD ready |

### .terraform.lock.hcl

This file pins exact provider versions. **Always commit it to git.**

```bash
# Regenerate lock file for all platforms
terraform providers lock \
  -platform=darwin_amd64 \
  -platform=darwin_arm64 \
  -platform=linux_amd64
```

---

## 🧹 Clean Up / Destroy

```bash
# Safe reverse-order teardown (recommended)
cd env/dev
bash destroy.sh

# Or via apply.sh shortcut
bash apply.sh destroy
```

---

## 🧱 Learning Terraform — What This Lab Teaches

This lab is structured so you learn Terraform concepts by reading the code.

### Core Concepts Covered

| Terraform Concept | Where You See It | What It Does |
|---|---|---|
| **Providers** | `main.tf` — `provider "aws"`, `provider "helm"`, `provider "kubernetes"` | Configures which cloud APIs Terraform talks to |
| **Modules** | `modules/vpc/`, `modules/eks/`, etc. | Reusable, self-contained infrastructure components |
| **Variables** | `variables.tf` + `terraform.tfvars` | Input parameters — keep config separate from logic |
| **Outputs** | `outputs.tf` | Expose values after apply (cluster name, URLs, ARNs) |
| **State** | `terraform.tfstate` / S3 backend | Terraform's record of what it manages |
| **Lock file** | `.terraform.lock.hcl` | Pins exact provider versions for reproducibility |
| **depends_on** | `main.tf` — every module block | Controls resource creation order |
| **count / for_each** | `modules/eks/main.tf` — GPU node group, `main.tf` — security groups | Conditional and looped resource creation |
| **dynamic blocks** | `modules/eks/main.tf` — `remote_access` | Conditionally include nested blocks |
| **data sources** | `main.tf` — `data "tls_certificate"` | Read existing infrastructure without creating it |
| **IRSA (OIDC)** | `main.tf` — `aws_iam_openid_connect_provider` | Kubernetes pods assume IAM roles securely |

### How to Explore

```bash
# See what Terraform will create before applying
terraform plan -var-file=terraform.tfvars

# See all resources Terraform manages
terraform state list

# Inspect a specific resource
terraform state show module.eks.aws_eks_cluster.tenant_cluster

# See outputs
terraform output

# See the dependency graph
terraform graph | dot -Tpng > graph.png
```

---

## ☸️ Learning Amazon EKS — What This Lab Teaches

### EKS Concepts Covered

| EKS Concept | Where You See It | What It Does |
|---|---|---|
| **Managed Control Plane** | `modules/eks/main.tf` — `aws_eks_cluster` | AWS manages etcd, API server, scheduler |
| **Managed Node Groups** | `modules/eks/main.tf` — `aws_eks_node_group` | AWS manages EC2 instances, auto-scaling, AMI updates |
| **OIDC Provider (IRSA)** | `main.tf` — `aws_iam_openid_connect_provider` | Pods get fine-grained IAM permissions without node-level access |
| **EKS Add-ons** | `modules/ebs_csi/`, `modules/vpc_cni/` | AWS-managed cluster components (CSI, CNI) with auto-updates |
| **Node Labels** | `modules/eks/main.tf` — `labels` block | `role=cpu`, `role=gpu`, `accelerator=nvidia` for scheduling |
| **Node Selectors** | `k8s/jobs/gpu-job.yaml` | Pods target specific node types |
| **Tolerations** | `k8s/jobs/gpu-job.yaml` | Pods tolerate GPU taints |
| **Helm on EKS** | `modules/helm_addons/`, `modules/helm_monitoring/` | Deploy complex apps via Helm charts |
| **ALB Ingress** | `main.tf` — `kubernetes_ingress_v1` | Expose services via AWS Application Load Balancer |
| **SPOT instances** | `terraform.tfvars` — `capacity_type = "SPOT"` | 60–70% cost savings for interruptible workloads |

### Key kubectl Commands

```bash
# Cluster info
kubectl cluster-info
kubectl get nodes -o wide
kubectl get nodes -L role -L accelerator

# Namespaces
kubectl get ns

# Pods across all namespaces
kubectl get pods -A

# GPU resources
kubectl describe node -l role=gpu | grep -A10 "Allocatable"

# Helm releases
helm list -A

# EKS add-ons
aws eks list-addons --cluster-name $(terraform output -raw eks_cluster_name)

# Service endpoints
kubectl get svc -A
kubectl get ingress -A
```

---

## 🏆 NVIDIA Professional Certification — Advanced Topics

The **Professional** certification goes deeper than Associate. These topics require
understanding even if you can't run all of them on a `g4dn.xlarge`.

### GPU Interconnects & Data Center Design

| Topic | Key Concepts |
|---|---|
| **NVLink** | High-bandwidth GPU-to-GPU interconnect (600 GB/s on H100). Replaces PCIe for multi-GPU communication. |
| **NVSwitch** | Full-mesh NVLink fabric connecting all GPUs in a node (e.g., DGX A100 has 6× NVSwitch). |
| **InfiniBand / RoCE** | Network fabrics for multi-node GPU clusters. InfiniBand offers RDMA for low-latency GPU-direct communication. |
| **GPUDirect RDMA** | GPU reads/writes directly to network without CPU involvement. Critical for distributed training. |
| **GPUDirect Storage** | GPU reads directly from NVMe/NFS storage, bypassing CPU memory. Used in data-heavy AI pipelines. |

### GPU Virtualization

| Topic | Key Concepts |
|---|---|
| **vGPU** | NVIDIA Virtual GPU — share a physical GPU among multiple VMs. Requires vGPU license. |
| **MIG** | Multi-Instance GPU — hardware-level GPU partitioning (A100/H100). Each MIG instance is fully isolated. |
| **Time-Slicing** | Software-based GPU sharing. Multiple pods share one GPU by taking turns. Lower isolation than MIG. |
| **MPS** | Multi-Process Service — lightweight GPU sharing for CUDA workloads. No memory isolation. |

### NVIDIA Software Stack (Deep Knowledge)

| Layer | Components | Purpose |
|---|---|---|
| **Driver** | `nvidia.ko` kernel module | Hardware abstraction, GPU initialization |
| **CUDA Runtime** | `libcudart.so` | Application-facing API for GPU compute |
| **cuDNN** | Deep Neural Network library | Optimized primitives for convolutions, RNNs, etc. |
| **TensorRT** | Inference optimization engine | Graph optimization, FP16/INT8 quantization |
| **NCCL** | Collective communication library | AllReduce, Broadcast across multiple GPUs/nodes |
| **DCGM** | Data Center GPU Manager | Health monitoring, diagnostics, policy enforcement |
| **Nsight** | Profiling tools | GPU kernel analysis, memory debugging |

### Exam Tip: Key `nvidia-smi` Commands

```bash
nvidia-smi                                # Overview: GPU name, driver, CUDA, utilization
nvidia-smi -q                             # Full query: all GPU properties
nvidia-smi -q -d MEMORY                   # Memory details only
nvidia-smi -q -d TEMPERATURE              # Thermal info
nvidia-smi -q -d POWER                    # Power consumption
nvidia-smi -q -d CLOCK                    # Current/max clock speeds
nvidia-smi -q -d ECC                      # ECC error counts (data center GPUs)
nvidia-smi -q -d PIDS                     # Processes using GPUs
nvidia-smi topo -m                        # GPU topology / NVLink map
nvidia-smi nvlink -s                      # NVLink status
nvidia-smi mig -lgip                      # List MIG GPU instance profiles
nvidia-smi mig -lgi                       # List created MIG GPU instances
nvidia-smi drain -p -1 -m 1              # Enable drain mode (maintenance)
nvidia-smi --query-gpu=name,memory.total,driver_version,pci.bus_id --format=csv
```

---

## 📝 NVIDIA Exam Study Checklist

Use this checklist alongside the lab exercises:

**Domain 1 — GPU Hardware & Architecture:**
- [ ] Run `nvidia-smi -q` and identify GPU name, architecture, memory type, PCIe bus
- [ ] Explain CUDA cores vs Tensor cores vs RT cores
- [ ] Understand GPU memory types: GDDR6 (consumer/T4) vs HBM2/HBM3 (data center)
- [ ] Know NVLink bandwidth vs PCIe bandwidth
- [ ] Explain NVSwitch role in DGX systems

**Domain 2 — GPU Software & Drivers:**
- [ ] Deploy GPU Operator and verify all 7 components are running
- [ ] Check driver version matches expected version
- [ ] Understand the CUDA compatibility matrix (driver ↔ CUDA toolkit ↔ cuDNN)
- [ ] Explain the NVIDIA Container Toolkit runtime hook flow

**Domain 3 — GPU in Containers & Kubernetes:**
- [ ] Deploy a pod requesting `nvidia.com/gpu: 1` and observe scheduling
- [ ] Explain role of device plugin, container toolkit, and runtime hook
- [ ] Know the difference between MIG, time-slicing, and MPS for GPU sharing
- [ ] Understand NVIDIA's `RuntimeClass` approach for GPU containers

**Domain 4 — GPU Monitoring & Management:**
- [ ] Query DCGM metrics via `curl` and identify key GPU health indicators
- [ ] Create a Grafana dashboard showing GPU utilization and temperature
- [ ] Trigger the `IdleGpuDetected` alert and understand why it fires
- [ ] Explain ECC errors: correctable vs uncorrectable, and when to replace a GPU
- [ ] Use `nvidia-smi drain` for maintenance operations

**Domain 5 — Multi-Instance GPU (MIG):**
- [ ] Explain MIG profiles, GPU instances, and compute instances
- [ ] Know which GPUs support MIG (A100, A30, H100) and which do not (T4, A10G, V100)
- [ ] Understand MIG device naming: `nvidia.com/mig-1g.10gb`
- [ ] Know how MIG interacts with the Kubernetes device plugin

---

## ⚠️ Important Notes

- This is a **lab/learning environment** — review all settings before using in production
- GPU instances are expensive — always scale to zero after lab sessions
- SPOT instances can be interrupted — do not use for long-running training
- **Never commit real passwords** — change `grafana_admin_password` before applying
- **Destroy properly** — always use `bash destroy.sh` (not raw `terraform destroy`)

---

## 📚 References

### NVIDIA Certification & Documentation
- [NVIDIA Certification Program](https://www.nvidia.com/en-us/training/certification/)
- [NVIDIA GPU Operator Documentation](https://docs.nvidia.com/datacenter/cloud-native/gpu-operator/latest/index.html)
- [NVIDIA DCGM Documentation](https://docs.nvidia.com/datacenter/dcgm/latest/user-guide/index.html)
- [NVIDIA Container Toolkit](https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/latest/index.html)
- [NVIDIA MIG User Guide](https://docs.nvidia.com/datacenter/tesla/mig-user-guide/index.html)
- [NVIDIA NCCL Documentation](https://docs.nvidia.com/deeplearning/nccl/user-guide/docs/index.html)
- [CUDA Compatibility Guide](https://docs.nvidia.com/deploy/cuda-compatibility/)

### Terraform Learning
- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [Terraform Tutorial — Get Started (AWS)](https://developer.hashicorp.com/terraform/tutorials/aws-get-started)
- [Terraform Best Practices](https://developer.hashicorp.com/terraform/cloud-docs/recommended-practices)
- [Terraform State Management](https://developer.hashicorp.com/terraform/language/state)

### Amazon EKS Learning
- [Amazon EKS Documentation](https://docs.aws.amazon.com/eks/latest/userguide/)
- [Amazon EKS Best Practices — GPU](https://aws.github.io/aws-eks-best-practices/gpu/)
- [EKS Workshop](https://www.eksworkshop.com/)
- [AWS Load Balancer Controller](https://kubernetes-sigs.github.io/aws-load-balancer-controller/)

### Monitoring
- [kube-prometheus-stack Helm Chart](https://github.com/prometheus-community/helm-charts/tree/main/charts/kube-prometheus-stack)
- [NVIDIA DCGM Grafana Dashboard (ID: 12239)](https://grafana.com/grafana/dashboards/12239)

---

## 🧹 Destroy — Clean Teardown

Always use the destroy script — it handles Kubernetes/Helm state cleanup in the correct order:

```bash
cd env/dev
bash destroy.sh
```

This performs a 4-step reverse-order teardown:
1. Remove in-cluster resources from Terraform state (prevents "Unauthorized" hangs)
2. Destroy Helm releases and EKS add-ons
3. Destroy EKS cluster, OIDC provider, and IAM roles
4. Destroy VPC, subnets, and security groups

> ⚠️ **Do NOT use raw `terraform destroy`** — it will hang when the Kubernetes provider
> tries to refresh resources inside the already-deleted EKS cluster.

---

## 🤝 Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines.

---

## 📄 License

This project is licensed under the [MIT License](LICENSE).

Use it, learn from it, fork it, improve it.
