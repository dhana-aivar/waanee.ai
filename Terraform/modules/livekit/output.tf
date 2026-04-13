output "namespace" {
  description = "LiveKit Kubernetes namespace"
  value       = kubernetes_namespace.livekit.metadata[0].name
}

output "redis_release_name" {
  description = "Redis Helm release name"
  value       = helm_release.redis.name
}

output "livekit_release_name" {
  description = "LiveKit Helm release name"
  value       = helm_release.livekit.name
}

output "redis_host" {
  description = "Redis internal cluster address"
  value       = "livekit-redis-master.livekit.svc.cluster.local:6379"
}
