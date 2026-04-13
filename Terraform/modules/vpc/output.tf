output "vpc_id" {
  description = "ID of the VPC."
  value       = module.vpc.vpc_id
}

output "public_subnet_ids" {
  description = "IDs of public subnets."
  value       = module.vpc.public_subnets
}

output "private_app_subnet_ids" {
  description = "IDs of private application subnets."
  value       = module.vpc.private_subnets
}

output "private_db_subnet_ids" {
  description = "IDs of private database subnets."
  value       = module.vpc.database_subnets
}

output "vpc_cidr_block" {
  description = "CIDR block of the VPC."
  value       = module.vpc.vpc_cidr_block
}
