# 🚀 Production-Grade AWS EKS Infrastructure — Terraform IaC

[![Terraform](https://img.shields.io/badge/Terraform-1.6%2B-7B42BC?logo=terraform)](https://www.terraform.io/)
[![AWS](https://img.shields.io/badge/AWS-EKS%20%7C%20VPC-FF9900?logo=amazon-aws)](https://aws.amazon.com/)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Validation](https://img.shields.io/badge/terraform%20validate-passing-brightgreen)](https://github.com/Mr-K-theDA/portfolio-aws-eks-tf/actions)
[![GitHub](https://img.shields.io/badge/GitHub-Mr--K--theDA-181717?logo=github)](https://github.com/Mr-K-theDA)

> A **production-ready, modular Terraform repository** that provisions a secure AWS networking layer (VPC) and a managed Kubernetes cluster (EKS). Built to demonstrate Infrastructure as Code best practices for cloud-native environments.

---

## 📐 Architecture Overview

```
┌──────────────────────────────────────────────────────┐
│                   AWS Account                        │
│                                                      │
│  ┌──────────────────────── VPC (10.0.0.0/16) ──────┐│
│  │                                                  ││
│  │  ┌─────────────────── Public Subnets ─────────┐  ││
│  │  │  AZ-a (10.0.1.0/24) ╔══════════╗          │  ││
│  │  │  AZ-b (10.0.2.0/24) ║ NAT GW   ║ ← EIP   │  ││
│  │  │  AZ-c (10.0.3.0/24) ╚══════════╝          │  ││
│  │  │              ▲  Internet Gateway ▼          │  ││
│  │  └─────────────────────────────────────────────┘  ││
│  │                                                  ││
│  │  ┌─────────────── Private Subnets ─────────────┐  ││
│  │  │  AZ-a (10.0.11.0/24) ┌──────────────────┐  │  ││
│  │  │  AZ-b (10.0.12.0/24) │  EKS Worker Nodes│  │  ││
│  │  │  AZ-c (10.0.13.0/24) │  (Managed Groups) │  │  ││
│  │  │                       └──────────────────┘  │  ││
│  │  └─────────────────────────────────────────────┘  ││
│  └──────────────────────────────────────────────────┘│
│                                                      │
│  EKS Control Plane (AWS Managed) ↔ CloudWatch Logs   │
│  OIDC Provider → IRSA (IAM Roles for Service Accts)  │
│  VPC Flow Logs → CloudWatch Log Group                │
└──────────────────────────────────────────────────────┘
```

### Key Design Decisions

| Concern | Solution | Rationale |
|---|---|---|
| **Network isolation** | Worker nodes in private subnets | Nodes have no direct internet inbound exposure |
| **Egress** | NAT Gateway per AZ | High availability; no single point of failure |
| **Cost vs. HA** | `single_nat_gateway` toggle | Save ~$100/mo in dev by sharing one NAT GW |
| **Auditability** | VPC Flow Logs → CloudWatch | Full network audit trail, 30-day retention |
| **API access** | Both public + private endpoints | Allows `kubectl` from workstation and CI/CD |
| **Workload identity** | OIDC provider + IRSA | Pod-level AWS permissions without long-lived credentials |
| **Observability** | Control plane logs (5 log types) | Full visibility into API, audit, auth, scheduler |
| **State management** | S3 + DynamoDB backend (commented) | Encrypted remote state with locking for teams |

---

## 📁 Repository Structure

```
portfolio-aws-eks-tf/
├── main.tf                   # Root module — wires VPC and EKS modules together
├── variables.tf              # All input variables with validation
├── outputs.tf                # Surface values for operators and CI/CD
├── providers.tf              # Provider configuration (AWS, Kubernetes, TLS)
├── terraform.tfvars.example  # Safe-to-commit variable value template
├── .gitignore                # Protects secrets and state files
│
└── modules/
    ├── vpc/
    │   ├── main.tf           # VPC, subnets, IGW, NAT GW, route tables, flow logs
    │   ├── variables.tf      # Module inputs
    │   ├── outputs.tf        # Module outputs
    │   └── versions.tf       # Provider version constraints
    │
    └── eks/
        ├── main.tf           # EKS cluster, node groups, IAM, security groups, OIDC
        ├── variables.tf      # Module inputs
        ├── outputs.tf        # Module outputs
        └── versions.tf       # Provider version constraints
```

---

## ✅ Prerequisites

Before running this code, ensure the following tools are installed and configured:

| Tool | Minimum Version | Install Guide |
|---|---|---|
| **Terraform** | `>= 1.6.0` | [terraform.io/downloads](https://developer.hashicorp.com/terraform/downloads) |
| **AWS CLI** | `>= 2.0` | [aws.amazon.com/cli](https://aws.amazon.com/cli/) |
| **kubectl** | `>= 1.28` | [kubernetes.io/docs](https://kubernetes.io/docs/tasks/tools/) |

**AWS Permissions Required:**

Your AWS principal must have permissions to create and manage: `VPC`, `EC2` (subnets, route tables, IGW, NAT GW, EIPs, security groups), `EKS`, `IAM` (roles, policies, OIDC providers), `CloudWatch Logs`, `S3` (for remote state), and `DynamoDB` (for state locking).

---

## 🚀 Usage

### 1. Clone and configure

```bash
git clone https://github.com/Mr-K-theDA/portfolio-aws-eks-tf.git
cd portfolio-aws-eks-tf

# Configure AWS credentials
aws configure
# or use environment variables:
# export AWS_ACCESS_KEY_ID="..."
# export AWS_SECRET_ACCESS_KEY="..."
# export AWS_DEFAULT_REGION="us-east-1"
```

### 2. Create your variable file

```bash
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your desired values
```

### 3. (Optional) Configure remote state backend

Uncomment and fill in the `backend "s3"` block in `providers.tf`:

```bash
# Create the S3 bucket and DynamoDB table first:
aws s3api create-bucket --bucket your-tf-state-bucket --region us-east-1
aws dynamodb create-table \
  --table-name terraform-locks \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST
```

### 4. Initialize, validate, and plan

```bash
# Download providers and modules
terraform init

# Validate configuration (no AWS credentials required)
terraform validate

# Format all files consistently
terraform fmt -recursive

# Preview changes before applying
terraform plan -out=eks.tfplan
```

### 5. Apply

```bash
terraform apply eks.tfplan
```

> ⚠️ **Cost Awareness**: Provisioning this infrastructure will incur AWS charges. The primary costs are the EKS control plane (~$0.10/hr), EC2 worker nodes, NAT Gateways, and data transfer. Always run `terraform destroy` when done experimenting.

### 6. Access the cluster

```bash
# Update kubeconfig (also shown as a Terraform output)
aws eks update-kubeconfig --region us-east-1 --name portfolio-eks-dev

# Verify connectivity
kubectl get nodes
kubectl get namespaces
```

### 7. Tear down

```bash
terraform destroy
```

---

## ⚙️ Configuration Reference

### Key Variables

| Variable | Default | Description |
|---|---|---|
| `aws_region` | `us-east-1` | Target AWS region |
| `project_name` | `portfolio-eks` | Resource name prefix |
| `environment` | `dev` | Deployment environment (`dev`, `staging`, `production`) |
| `kubernetes_version` | `1.29` | EKS Kubernetes version |
| `single_nat_gateway` | `false` | Use one shared NAT GW (dev cost-saving) |
| `node_groups` | See tfvars | Map of managed node group specs |

### Node Group Customization

Add additional node groups in your `terraform.tfvars` for workload separation:

```hcl
node_groups = {
  general = {
    instance_types = ["m5.large"]
    min_size       = 2
    max_size       = 10
    desired_size   = 3
    disk_size_gb   = 50
    labels         = { role = "general" }
    taints         = []
  }
  spot = {
    instance_types = ["m5.large", "m5a.large", "m5d.large"]
    min_size       = 0
    max_size       = 20
    desired_size   = 3
    disk_size_gb   = 50
    labels         = { role = "spot" }
    taints = [{
      key    = "spot"
      value  = "true"
      effect = "NO_SCHEDULE"
    }]
  }
}
```

---

## 🔒 Security Highlights

- **No public worker nodes** — all EC2 instances run in private subnets
- **Minimal IAM** — node groups use AWS-managed policies only (no wildcard `*` policies)
- **IRSA-ready** — OIDC provider provisioned; workloads can assume IAM roles without node-level credentials
- **VPC Flow Logs** — all network traffic is captured and retained for 30 days
- **Full control plane logging** — API, audit, authenticator, controller manager, and scheduler logs shipped to CloudWatch
- **Restrictable public endpoint** — `public_access_cidrs` can be set to your office IP in production
- **No credentials in code** — uses AWS provider defaults (env vars, instance profile, SSO)

---

## 🛣️ Roadmap / Next Steps

- [ ] Add `aws-auth` ConfigMap management for RBAC
- [ ] Deploy [AWS Load Balancer Controller](https://kubernetes-sigs.github.io/aws-load-balancer-controller/) via Helm
- [ ] Add [Cluster Autoscaler](https://github.com/kubernetes/autoscaler) with IRSA
- [ ] Integrate [External DNS](https://github.com/kubernetes-sigs/external-dns) for Route53
- [ ] Add [Amazon EBS CSI Driver](https://github.com/kubernetes-sigs/aws-ebs-csi-driver) for persistent volumes
- [ ] Wire up CI/CD pipeline (GitHub Actions + `terraform plan` on PR, `apply` on merge)
- [ ] Add [Checkov](https://www.checkov.io/) static analysis to CI pipeline

---

## 📄 License

This project is licensed under the MIT License — see [LICENSE](LICENSE) for details.

---

<p align="center">Built with ❤️ by <a href="https://github.com/Mr-K-theDA">Mr-K-theDA</a> — demonstrating production-grade Infrastructure as Code.</p>
