# Wanee.ai deployment

This document describes what this repository provisions and how to deploy it safely on AWS.

## What this repository does

This repo is **infrastructure-as-code for Wanee** on Amazon Web Services. It uses **Terraform** split into three independent **root modules** (each with its own remote state), plus **CloudFormation** templates to bootstrap the Terraform backend.

| Layer | Path | Purpose |
|--------|------|---------|
| **Remote state bootstrap** | `cloudformation/` | Creates the S3 bucket for Terraform state, DynamoDB table for state locking, and an optional IAM role for operators/CI. |
| **VPC** | `Terraform/modules/vpc/` | VPC with public subnets, private application subnets, and private database subnets (via [terraform-aws-modules/vpc](https://github.com/terraform-aws-modules/terraform-aws-vpc)). Subnets are tagged for Kubernetes load balancers and cluster association. |
| **EKS** | `Terraform/modules/eks/` | Amazon EKS cluster, managed node groups (general, LiveKit-dedicated with taints, and worker), core addons (CoreDNS, kube-proxy, VPC CNI, EBS CSI), and the **AWS Load Balancer Controller** so Kubernetes `Ingress` resources can create ALBs. Reads VPC outputs from remote state. |
| **LiveKit** | `Terraform/modules/livekit/` | Namespace `livekit`, **Bitnami Redis** (Helm), and **LiveKit Server** (Helm) with an **internet-facing ALB ingress**, TLS via **ACM**, TURN domain, and scheduling onto the LiveKit-tainted node group. Reads EKS outputs from remote state. |

Shared environment values for development (region, CIDRs, cluster name, domains, state keys, and so on) live in:

`Terraform/environments/dev.tfvars`

The three Terraform roots intentionally use **separate state files** (different S3 keys) so VPC, EKS, and LiveKit can be planned and applied in a clear order without one giant monolith.

## Prerequisites

- **Terraform** `>= 1.5.0` (see each module’s `versions.tf`).
- **AWS CLI** configured with credentials that can create the resources in your target account and region.
- **`kubectl`** and **`helm`** for the EKS and LiveKit modules (providers use `aws eks get-token` for cluster auth).
- **ACM certificate** in the same region as the cluster (for example `ap-south-1`) covering your LiveKit and TURN hostnames; its ARN is set in tfvars as `acm_cert_arn`.
- **DNS**: after LiveKit creates an ALB, point `livekit_domain` (and related records for TURN as required by your setup) at the load balancer hostname.

Optional but recommended for contributors: run `./security/setup.sh` once after clone (see the root `README.md`) so pre-commit secret scanning is enabled and **`.git/info/exclude`** is updated with Terraform-local patterns (this repo does not ship a committed `.gitignore`).

## Bootstrap: Terraform remote state (first time only)

Terraform is configured to use an **S3 backend** with **DynamoDB locking**. Create those resources (and optionally an operator IAM role) **before** the first `terraform init` in any module.

Typical order:

1. **S3 state bucket** — `cloudformation/s3-terraform-backend.yaml`  
   Example (adjust bucket name; it must be globally unique):

   ```bash
   aws cloudformation deploy \
     --region ap-south-1 \
     --stack-name wanee-terraform-state-s3 \
     --template-file cloudformation/s3-terraform-backend.yaml \
     --parameter-overrides StateBucketName=wanee-mumbai-terraform-state
   ```

2. **DynamoDB lock table** — `cloudformation/dynamodb-terraform-locks.yaml`  
   The table’s primary key must be **`LockID` (String)** — this matches Terraform’s S3 backend.

   ```bash
   aws cloudformation deploy \
     --region ap-south-1 \
     --stack-name wanee-terraform-state-locks \
     --template-file cloudformation/dynamodb-terraform-locks.yaml \
     --parameter-overrides LockTableName=wanee-terraform-lock
   ```

3. **Optional: IAM role for Terraform** — `cloudformation/iam-terraform-backend-operator.yaml`  
   Use this if you want a dedicated role (or CI) to assume with least-privilege access to the state bucket and lock table. See the comments at the top of that template for `TrustPrincipalArn` and parameter examples.

4. **Align backend config** — Each module has `backend/dev.conf` listing `bucket`, `key`, `region`, and `dynamodb_table`. These must match the resources you created (see `Terraform/modules/*/backend/dev.conf`).

## Configure variables

1. Copy or edit `Terraform/environments/dev.tfvars` for your account: **region**, **CIDRs**, **cluster name**, **state bucket/key names**, **`acm_cert_arn`**, **`turn_domain`**, **`livekit_domain`**, and **tags**.
2. **Do not commit real secrets.** For LiveKit, set sensitive values via environment variables before `apply`:

   ```bash
   export TF_VAR_livekit_api_key="..."
   export TF_VAR_livekit_api_secret="..."
   export TF_VAR_redis_password="..."
   ```

3. Replace placeholder `acm_cert_arn` in tfvars with a real ACM ARN for your account and certificate.

Subnet tags in tfvars must stay consistent with your **actual** EKS cluster name if you change `cluster_name` (Kubernetes subnet discovery tags).

## Deploy order (Terraform)

Apply **VPC → EKS → LiveKit**. Each step uses the same shared tfvars file and that module’s backend config.

### 1. VPC

From `Terraform/modules/vpc/`:

```bash
terraform init -backend-config=backend/dev.conf
terraform plan -var-file=../../environments/dev.tfvars
terraform apply -var-file=../../environments/dev.tfvars
```

State key (default in `backend/dev.conf`): `mumbai/vpc/terraform.tfstate`.

### 2. EKS

From `Terraform/modules/eks/`:

```bash
terraform init -backend-config=backend/dev.conf
terraform plan -var-file=../../environments/dev.tfvars
terraform apply -var-file=../../environments/dev.tfvars
```

This module reads **VPC remote state** using `vpc_state_bucket`, `vpc_state_key`, and `vpc_state_region` from tfvars.

Managed node groups ship with **`desired_size` / `min_size` set to 0** in code — scale them up for a working cluster (AWS Console, `aws eks update-nodegroup-config`, or a tfvars-driven change if you extend the module to expose those sizes).

### 3. LiveKit

From `Terraform/modules/livekit/`:

```bash
terraform init -backend-config=backend/dev.conf
terraform plan -var-file=../../environments/dev.tfvars
terraform apply -var-file=../../environments/dev.tfvars
```

This root reads **EKS remote state** (`eks_state_bucket`, `eks_state_key`). It installs Redis and LiveKit via Helm and configures ingress for **HTTPS on port 443** using your ACM certificate.

## After apply

- **kubectl**: update kubeconfig for your cluster, for example:

  ```bash
  aws eks update-kubeconfig --name <cluster_name> --region <aws_region>
  ```

- **DNS**: resolve `livekit_domain` (and TURN-related DNS per LiveKit/your docs) to the ALB hostname shown by Kubernetes/AWS after the ingress is ready.
- **Capacity**: ensure at least one node group has **desired capacity > 0** and that LiveKit pods can land on nodes with the `livekit` taint / `role: livekit` selector as defined in `livekit-values.yaml`.

## Repository layout (quick reference)

```text
cloudformation/           # S3 state bucket, DynamoDB locks, optional IAM operator role
Terraform/
  environments/dev.tfvars # Shared dev variables for all three roots
  modules/vpc/            # VPC root
  modules/eks/            # EKS + AWS LB Controller root
  modules/livekit/        # LiveKit + Redis Helm releases root
security/                 # Pre-commit / secret scanning (see README.md)
```

## Further reading

- Root `README.md` — security setup for contributors.
- Inline comments in `Terraform/environments/dev.tfvars` — copy-paste commands per module.
- `SECURITY-PIPELINE.md` — CI security scanning notes if you use GitHub Actions in this repo.
