variable "aws_region" {
  description = "AWS region for the VPC and related resources."
  type        = string
  default     = "ap-south-1"
}

variable "vpc_name" {
  description = "Name tag and logical name for the VPC."
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC."
  type        = string
}

variable "azs" {
  description = "Availability zones to use for subnet placement."
  type        = list(string)
}

variable "public_subnets" {
  description = "CIDR blocks for public subnets."
  type        = list(string)
}

variable "private_app_subnets" {
  description = "CIDR blocks for private application subnets."
  type        = list(string)
}

variable "private_db_subnets" {
  description = "CIDR blocks for private database subnets."
  type        = list(string)
}

variable "public_subnet_tags" {
  description = "Tags to apply to public subnets."
  type        = map(string)
}

variable "private_app_subnet_tags" {
  description = "Tags to apply to private application subnets."
  type        = map(string)
}

variable "tags" {
  description = "Common tags to apply to the VPC and supported resources."
  type        = map(string)
}

# Optional — present when using environments/dev.tfvars with the EKS stack (ignored by this module).
variable "environment" {
  type        = string
  nullable    = true
  default     = null
  description = "Unused by VPC; allows a shared dev.tfvars with other roots."
}

variable "project_name" {
  type        = string
  nullable    = true
  default     = null
  description = "Unused by VPC; allows a shared dev.tfvars with other roots."
}

variable "single_nat_gateway" {
  type        = bool
  nullable    = true
  default     = null
  description = "Unused by VPC; allows a shared dev.tfvars with other roots."
}

variable "cluster_name" {
  type        = string
  nullable    = true
  default     = null
  description = "Unused by VPC; EKS cluster name from shared dev.tfvars."
}

variable "kubernetes_version" {
  type        = string
  nullable    = true
  default     = null
  description = "Unused by VPC; EKS version from shared dev.tfvars."
}

variable "vpc_state_bucket" {
  type        = string
  nullable    = true
  default     = null
  description = "Unused by VPC; remote state bucket for EKS root."
}

variable "vpc_state_key" {
  type        = string
  nullable    = true
  default     = null
  description = "Unused by VPC; remote state key for EKS root."
}

variable "vpc_state_region" {
  type        = string
  nullable    = true
  default     = null
  description = "Unused by VPC; remote state region for EKS root."
}

# Optional — present when using environments/dev.tfvars with the LiveKit stack (ignored by this module).
variable "eks_state_bucket" {
  type        = string
  nullable    = true
  default     = null
  description = "Unused by VPC; EKS state bucket for LiveKit root."
}

variable "eks_state_key" {
  type        = string
  nullable    = true
  default     = null
  description = "Unused by VPC; EKS state key for LiveKit root."
}

variable "turn_domain" {
  type        = string
  nullable    = true
  default     = null
  description = "Unused by VPC; LiveKit TURN domain."
}

variable "livekit_domain" {
  type        = string
  nullable    = true
  default     = null
  description = "Unused by VPC; LiveKit ingress host."
}

variable "acm_cert_arn" {
  type        = string
  nullable    = true
  default     = null
  description = "Unused by VPC; ACM cert for LiveKit ingress."
}

variable "livekit_api_key" {
  type        = string
  nullable    = true
  default     = null
  sensitive   = true
  description = "Unused by VPC; LiveKit API key when using shared tfvars."
}

variable "livekit_api_secret" {
  type        = string
  nullable    = true
  default     = null
  sensitive   = true
  description = "Unused by VPC; LiveKit API secret when using shared tfvars."
}

variable "redis_password" {
  type        = string
  nullable    = true
  default     = null
  sensitive   = true
  description = "Unused by VPC; Redis password when using shared tfvars."
}
