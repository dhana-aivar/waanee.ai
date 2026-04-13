provider "aws" {
  region = var.aws_region
}

data "terraform_remote_state" "eks" {
  backend = "s3"

  config = {
    bucket = var.eks_state_bucket
    key    = var.eks_state_key
    region = var.aws_region
  }
}

data "aws_caller_identity" "current" {}

provider "kubernetes" {
  host                   = data.terraform_remote_state.eks.outputs.cluster_endpoint
  cluster_ca_certificate = base64decode(data.terraform_remote_state.eks.outputs.cluster_certificate_authority_data)

  exec {
    api_version = "client.authentication.k8s.io/v1beta1"
    command     = "aws"
    args        = ["eks", "get-token", "--cluster-name", var.cluster_name, "--region", var.aws_region]
  }
}

provider "helm" {
  kubernetes = {
    host                   = data.terraform_remote_state.eks.outputs.cluster_endpoint
    cluster_ca_certificate = base64decode(data.terraform_remote_state.eks.outputs.cluster_certificate_authority_data)

    exec = {
      api_version = "client.authentication.k8s.io/v1beta1"
      command     = "aws"
      args        = ["eks", "get-token", "--cluster-name", var.cluster_name, "--region", var.aws_region]
    }
  }
}

# ── 1. Kubernetes Namespace ──
resource "kubernetes_namespace" "livekit" {
  metadata {
    name = "livekit"
    labels = {
      "app.kubernetes.io/managed-by" = "terraform"
      Environment                    = lookup(var.tags, "Environment", "production")
      Project                        = lookup(var.tags, "Project", "wanee")
    }
  }
}

# ── 2. Bitnami Redis Helm Release ──
resource "helm_release" "redis" {
  name       = "livekit-redis"
  repository = "https://charts.bitnami.com/bitnami"
  chart      = "redis"
  namespace  = kubernetes_namespace.livekit.metadata[0].name
  version    = "19.6.4"

  set = [
    {
      name  = "auth.enabled"
      value = "true"
    },
    {
      name  = "master.persistence.size"
      value = "8Gi"
    },
    {
      name  = "replica.replicaCount"
      value = "1"
    },
    {
      name  = "master.nodeSelector.role"
      value = "general"
    },
  ]

  set_sensitive = [
    {
      name  = "auth.password"
      value = var.redis_password
      type  = "string"
    },
  ]

  depends_on = [kubernetes_namespace.livekit]
}

# ── 3. LiveKit Server Helm Release ──
resource "helm_release" "livekit" {
  name       = "livekit-server"
  repository = "https://helm.livekit.io"
  chart      = "livekit-server"
  namespace  = kubernetes_namespace.livekit.metadata[0].name

  values = [
    templatefile("${path.module}/livekit-values.yaml", {
      livekit_api_key    = var.livekit_api_key
      livekit_api_secret = var.livekit_api_secret
      redis_password     = var.redis_password
      turn_domain        = var.turn_domain
      livekit_domain     = var.livekit_domain
      acm_cert_arn       = var.acm_cert_arn
    })
  ]

  depends_on = [helm_release.redis]
}
