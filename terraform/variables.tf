variable "cluster_name" {
  description = "Name of the Minikube cluster"
  type        = string
  default     = "devops-gitops"
}

variable "driver" {
  description = "Driver used to run Minikube"
  type        = string
  default     = "docker"
}

variable "kubernetes_version" {
  description = "Kubernetes version for the Minikube cluster"
  type        = string
  default     = "v1.36.1"
}
