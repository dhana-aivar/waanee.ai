# Shared dev values — Mumbai (ap-south-1).
#
# VPC (from Terraform/modules/vpc):
#   terraform init -backend-config=backend/dev.conf
#   terraform apply -var-file=../../environments/dev.tfvars
#
# EKS (from Terraform/modules/eks):
#   terraform init -backend-config=backend/dev.conf
#   terraform apply -var-file=../../environments/dev.tfvars
#
# LiveKit (from Terraform/modules/livekit):
#   terraform init -backend-config=backend/dev.conf
#   terraform apply -var-file=../../environments/dev.tfvars

aws_region    = "ap-south-1"
environment   = "dev"
project_name  = "wanee"

# ── VPC ──────────────────────────────

vpc_name   = "wanee-mumbai-vpc"
vpc_cidr   = "10.20.0.0/16"
azs        = ["ap-south-1a", "ap-south-1b", "ap-south-1c"]
public_subnets      = ["10.20.1.0/24", "10.20.2.0/24", "10.20.3.0/24"]
private_app_subnets = ["10.20.11.0/24", "10.20.12.0/24", "10.20.13.0/24"]
private_db_subnets  = ["10.20.21.0/24", "10.20.22.0/24", "10.20.23.0/24"]

public_subnet_tags = {
  "kubernetes.io/role/elb"                 = "1"
  "kubernetes.io/cluster/wanee-mumbai-eks" = "shared"
}
private_app_subnet_tags = {
  "kubernetes.io/role/internal-elb"        = "1"
  "kubernetes.io/cluster/wanee-mumbai-eks" = "shared"
}

single_nat_gateway = true

# ── EKS ──────────────────────────────
cluster_name       = "wanee-mumbai-eks"
kubernetes_version = "1.32"
vpc_state_bucket   = "wanee-mumbai-terraform-state"
vpc_state_key      = "mumbai/vpc/terraform.tfstate"
vpc_state_region   = "ap-south-1"
# SG rules in modules/eks use vpc_cidr (same as vpc_cidr above: 10.20.0.0/16).

# ── LiveKit ───────────────────────────
# cluster_name and aws_region are defined above for EKS.
eks_state_bucket = "wanee-mumbai-terraform-state"
eks_state_key    = "mumbai/eks/terraform.tfstate"
turn_domain      = "turn.wanee.ai"
livekit_domain   = "livekit.wanee.ai"
# Replace ACCOUNT_ID and CERT_ID with your AWS account and ACM certificate ID.
acm_cert_arn = "arn:aws:acm:ap-south-1:ACCOUNT_ID:certificate/CERT_ID"

# Sensitive — do not put real secrets in git. Export before apply for LiveKit:
#   export TF_VAR_livekit_api_key="..."
#   export TF_VAR_livekit_api_secret="..."
#   export TF_VAR_redis_password="..."

tags = {
  Environment = "production"
  Region      = "ap-south-1"
  Project     = "wanee"
  ManagedBy   = "terraform"
}
