variable "aws_region" {
  type        = string
  description = "AWS region"
  default     = "ap-south-1"
}

variable "cluster_name" {
  type        = string
  description = "EKS cluster name"
}

variable "eks_state_bucket" {
  type        = string
  description = "S3 bucket holding the EKS root Terraform state"
}

variable "eks_state_key" {
  type        = string
  description = "S3 key for the EKS root Terraform state"
}

variable "livekit_api_key" {
  type        = string
  sensitive   = true
  description = "LiveKit API key"
}

variable "livekit_api_secret" {
  type        = string
  sensitive   = true
  description = "LiveKit API secret"
}

variable "redis_password" {
  type        = string
  sensitive   = true
  description = "Redis auth password"
}

variable "turn_domain" {
  type        = string
  description = "TURN server domain e.g. turn.wanee.ai"
}

variable "livekit_domain" {
  type        = string
  description = "LiveKit server domain e.g. livekit.wanee.ai"
}

variable "acm_cert_arn" {
  type        = string
  description = "ACM certificate ARN in ap-south-1 for ALB HTTPS"
}

variable "tags" {
  type        = map(string)
  default     = {}
  description = "Common resource tags"
}

# ── Optional: shared environments/dev.tfvars with VPC / EKS roots ──────────

variable "environment" {
  type     = string
  nullable = true
  default  = null
}

variable "project_name" {
  type     = string
  nullable = true
  default  = null
}

variable "vpc_name" {
  type     = string
  nullable = true
  default  = null
}

variable "vpc_cidr" {
  type     = string
  nullable = true
  default  = null
}

variable "azs" {
  type     = list(string)
  nullable = true
  default  = null
}

variable "public_subnets" {
  type     = list(string)
  nullable = true
  default  = null
}

variable "private_app_subnets" {
  type     = list(string)
  nullable = true
  default  = null
}

variable "private_db_subnets" {
  type     = list(string)
  nullable = true
  default  = null
}

variable "public_subnet_tags" {
  type     = map(string)
  nullable = true
  default  = null
}

variable "private_app_subnet_tags" {
  type     = map(string)
  nullable = true
  default  = null
}

variable "single_nat_gateway" {
  type     = bool
  nullable = true
  default  = null
}

variable "kubernetes_version" {
  type     = string
  nullable = true
  default  = null
}

variable "vpc_state_bucket" {
  type     = string
  nullable = true
  default  = null
}

variable "vpc_state_key" {
  type     = string
  nullable = true
  default  = null
}

variable "vpc_state_region" {
  type     = string
  nullable = true
  default  = null
}
