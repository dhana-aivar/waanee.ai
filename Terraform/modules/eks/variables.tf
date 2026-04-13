variable "aws_region" {
  type    = string
  default = "ap-south-1"
}

variable "cluster_name" {
  type = string
}

variable "kubernetes_version" {
  type    = string
  default = "1.32"
}

variable "vpc_state_bucket" {
  type = string
}

variable "vpc_state_key" {
  type = string
}

variable "vpc_state_region" {
  type    = string
  default = "ap-south-1"
}

variable "tags" {
  type    = map(string)
  default = {}
}

# Declared so environments/dev.tfvars can be shared with the VPC stack (ignored by this root).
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

# Optional — present when using environments/dev.tfvars with the LiveKit stack (ignored by this root).
variable "eks_state_bucket" {
  type     = string
  nullable = true
  default  = null
}

variable "eks_state_key" {
  type     = string
  nullable = true
  default  = null
}

variable "turn_domain" {
  type     = string
  nullable = true
  default  = null
}

variable "livekit_domain" {
  type     = string
  nullable = true
  default  = null
}

variable "acm_cert_arn" {
  type     = string
  nullable = true
  default  = null
}

variable "livekit_api_key" {
  type      = string
  nullable  = true
  default   = null
  sensitive = true
}

variable "livekit_api_secret" {
  type      = string
  nullable  = true
  default   = null
  sensitive = true
}

variable "redis_password" {
  type      = string
  nullable  = true
  default   = null
  sensitive = true
}
