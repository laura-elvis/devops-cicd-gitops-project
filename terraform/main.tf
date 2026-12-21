resource "minikube_cluster" "cluster" {

  cluster_name = var.cluster_name

  driver = var.driver

  addons = [
    "default-storageclass",
    "storage-provisioner"
  ]
}
