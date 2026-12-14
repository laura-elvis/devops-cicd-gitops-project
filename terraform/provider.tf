terraform {
  required_version = ">= 1.5.0"

  required_providers {
    minikube = {
      source = "scott-the-programmer/minikube"
    }

    kubernetes = {
      source = "hashicorp/kubernetes"
    }
  }
}
