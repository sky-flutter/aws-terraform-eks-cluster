# AWS Terraform EKS Cluster — AWS EKS foundation (Terraform)

Terraform project that provisions **VPC networking** and an **Amazon EKS** cluster with a **managed node group**, plus IAM and security primitives needed for a minimal Kubernetes control plane and workers. State is stored in a **remote S3 backend** (see `terraform/main.tf`).

This is **cluster-level** infrastructure—not application Helm values or ECR repositories (those live in **`app-deployments`** and **`aws_ecr_terraform`**, respectively).

## What gets created (high level)

| Area | Resources (representative) |
|------|------------------------------|
| **Network** | VPC (`10.0.0.0/16`), two subnets, internet gateway, route table |
| **EKS** | Control plane, cluster security group (API access pattern in `eks-cluster.tf`) |
| **Nodes** | Managed node group attached to the cluster subnets |
| **IAM** | Cluster role and worker node role with standard AWS-managed policy attachments |
| **Outputs** | Kubeconfig-style material and `aws-auth` ConfigMap snippet (`output.tf`) |

**Workstation API access:** `workstation-external-ip.tf` resolves your public IP for ingress rules on the cluster security group (illustrative pattern—review for your security model before production).

## Repository layout

| Path | Purpose |
|------|---------|
| `terraform/main.tf` | Backend, AWS provider, default tags, provider pins |
| `terraform/vpc.tf` | VPC, subnets, IGW, routes |
| `terraform/eks-cluster.tf` | EKS cluster, cluster SG, control-plane IAM |
| `terraform/eks-worker-nodes.tf` | Node group and worker IAM |
| `terraform/workstation-external-ip.tf` | Data source for operator IP / CIDR |
| `terraform/variables.tf` | `region`, `cluster-name`, optional legacy access key variables |
| `terraform/locals.tf` | Environment / tagging helpers |
| `terraform/output.tf` | Printed kubeconfig fragment and `aws-auth` template |
| `terraform/env/dev.tfvars` | Example variable file (**placeholders only**—do not commit real secrets) |
| `.github/workflows/main.yaml` | On push to `main`: init, fmt check, validate, plan, apply |

## Prerequisites

- **AWS account** and credentials with permissions for VPC, EKS, EC2, IAM, etc.
- **S3 bucket** `rx-terraform-state-bucket` (or change the `backend "s3"` block to your bucket) **before** `terraform init`.
- **Terraform** ≥ version compatible with the locked provider (`~> 4.33` AWS provider in code).

### Credentials

Prefer **`aws configure`**, **`AWS_PROFILE`**, or CI OIDC—not long-lived keys in `.tfvars` checked into Git. The sample `terraform/env/dev.tfvars` uses placeholders; replace with a secure flow (`TF_VAR_*` environment variables in CI, or `-var-file` from a secrets store).

### GitHub Actions note

The workflow uses `aws-actions/configure-aws-credentials` with `aws-region: ${{ env.AWS_REGION }}`. Define **`env.AWS_REGION`** at the job or workflow level (for example `ap-south-1` to match `variables.tf` defaults) so the configure step receives an explicit region.

## Local usage

```bash
cd terraform
export AWS_REGION=ap-south-1   # if not using tfvars
terraform init
terraform plan -var="cluster-name=your-cluster-name"
terraform apply
```

Use **`-var-file=env/dev.tfvars`** only if your tfvars contain non-secret overrides; never commit access keys.

## After apply

- Configure **kubectl** against the EKS endpoint (use output guidance and `aws eks update-kubeconfig` in real workflows).
- Apply **`aws-auth` / access entry** patterns appropriate for your EKS version so nodes can join (the repo outputs a ConfigMap-oriented snippet for older-style workflows—validate against current EKS guidance).

## Related repositories / folders

- **`aws_ecr_terraform`** — ECR repositories for application images.
- **`apps`** — Service source and image CI.
- **`platform-helm-charts`** + **`app-deployments`** — Workloads on top of this cluster.
