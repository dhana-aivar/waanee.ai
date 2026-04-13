module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 20.0"

  cluster_name    = var.cluster_name
  cluster_version = var.kubernetes_version

  vpc_id                   = data.terraform_remote_state.vpc.outputs.vpc_id
  subnet_ids               = data.terraform_remote_state.vpc.outputs.private_app_subnet_ids
  control_plane_subnet_ids = data.terraform_remote_state.vpc.outputs.private_app_subnet_ids

  cluster_endpoint_public_access  = true
  cluster_endpoint_private_access = true
  enable_irsa                     = true

  cluster_compute_config = {
    enabled = false
  }

  cluster_addons = {
    coredns            = { most_recent = true }
    kube-proxy         = { most_recent = true }
    vpc-cni            = { most_recent = true }
    aws-ebs-csi-driver = { most_recent = true }
  }

  eks_managed_node_groups = {

    ondemand-general-ng = {
      instance_types     = ["c5a.xlarge", "c5.xlarge"]
      capacity_type      = "ON_DEMAND"
      min_size           = 0
      max_size           = 10
      desired_size       = 0
      labels             = { role = "general" }
      node_repair_config = { enabled = true }
    }

    ondemand-Livekit-server-ng = {
      instance_types = ["c5.xlarge", "c5a.xlarge"]
      capacity_type  = "ON_DEMAND"
      min_size       = 0
      max_size       = 20
      desired_size   = 0
      labels         = { role = "livekit" }
      taints = [
        {
          key    = "livekit"
          value  = "true"
          effect = "NO_SCHEDULE"
        }
      ]
      node_repair_config = { enabled = false }
    }

    ondemand-worker-ng = {
      instance_types     = ["t3.medium", "t3a.medium"]
      capacity_type      = "ON_DEMAND"
      min_size           = 0
      max_size           = 20
      desired_size       = 0
      labels             = { role = "worker" }
      node_repair_config = { enabled = true }
    }
  }

  tags = var.tags
}
