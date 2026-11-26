terraform {
  required_providers {
    kind = {
      source  = "tehcyx/kind"
      version = "0.4.0"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "2.12.1"
    }
  }
}

provider "kind" {}

resource "kind_cluster" "default" {
  name           = "phoenix-cluster"
  wait_for_ready = true
}

provider "helm" {
  kubernetes {
    host                   = kind_cluster.default.endpoint
    client_certificate     = kind_cluster.default.client_certificate
    client_key             = kind_cluster.default.client_key
    cluster_ca_certificate = kind_cluster.default.cluster_ca_certificate
  }
}

resource "helm_release" "flask_app" {
  name       = "devops-app"
  chart      = "./helm-chart"
  namespace  = "default"
}
