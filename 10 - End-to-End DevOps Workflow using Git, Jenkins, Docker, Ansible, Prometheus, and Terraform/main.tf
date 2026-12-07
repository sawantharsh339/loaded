# ==============================================================================
# Terraform Infrastructure-as-Code (Local Execution Target via Docker Provider)
# SAKEC DevSecOps Lab (CSLOR2VS301) - Experiment 10
# Student: Yash Waghdhare | Workstation: SAKEC-CYBER-PC11
# Note: See cloud_infra.tf for AWS, GCP, and Azure multi-cloud definitions.
# ==============================================================================

terraform {
  required_version = ">= 1.5.0"
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0.1"
    }
  }
}

provider "docker" {}

# 1. Isolated Docker Bridge Network for Application & Monitoring Stack
resource "docker_network" "devsecops_net" {
  name = "devsecops_network"
}

# 2. Hardened Alpine NGINX Base Image
resource "docker_image" "portfolio_img" {
  name         = "nginx:1.27-alpine"
  keep_locally = true
}

# 3. Official NGINX Prometheus Exporter Image
resource "docker_image" "nginx_exporter_img" {
  name         = "nginx/nginx-prometheus-exporter:1.3.0"
  keep_locally = true
}

# 4. Provisioned Production Web Container (Port 8085)
resource "docker_container" "portfolio_prod" {
  image   = docker_image.portfolio_img.image_id
  name    = "portfolio-prod-app"
  restart = "unless-stopped"

  networks_advanced {
    name = docker_network.devsecops_net.name
  }

  ports {
    internal = 80
    external = 8085
  }

  volumes {
    host_path      = abspath("${path.module}/index.html")
    container_path = "/usr/share/nginx/html/index.html"
    read_only      = true
  }

  volumes {
    host_path      = abspath("${path.module}/nginx.conf")
    container_path = "/etc/nginx/conf.d/default.conf"
    read_only      = true
  }
}

# 5. Provisioned Prometheus Metrics Exporter Container (Port 9113)
resource "docker_container" "nginx_exporter" {
  image   = docker_image.nginx_exporter_img.image_id
  name    = "nginx-exporter"
  restart = "unless-stopped"
  depends_on = [
    docker_container.portfolio_prod
  ]

  command = [
    "--nginx.scrape-uri=http://portfolio-prod-app:80/stub_status"
  ]

  networks_advanced {
    name = docker_network.devsecops_net.name
  }

  ports {
    internal = 9113
    external = 9113
  }
}

output "application_url" {
  description = "Live URL for the Terraform-provisioned portfolio web app"
  value       = "http://localhost:8085"
}

output "metrics_exporter_url" {
  description = "Prometheus metrics scrape endpoint for NGINX telemetry"
  value       = "http://localhost:9113/metrics"
}
