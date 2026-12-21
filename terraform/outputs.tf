output "cluster_name" {
  description = "Name of the provisioned cluster"
  value       = minikube_cluster.cluster.cluster_name
}

output "kubernetes_host" {
  description = "Kubernetes API server endpoint"
  value       = minikube_cluster.cluster.host
}
