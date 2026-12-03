terraform {
  required_version = ">= 1.6.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 6.0"
    }
  }

  # Remote GCS backend example (configure per environment state bucket/prefix):
  # backend "gcs" {
  #   bucket = "<dev-tfstate-bucket>"
  #   prefix = "cloudrun/dev"
  # }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

variable "project_id" {
  type = string
}

variable "region" {
  type    = string
  default = "us-central1"
}

variable "image" {
  type = string
}

module "cloud_run_service" {
  source = "../../modules/cloud_run"

  project_id            = var.project_id
  region                = var.region
  environment           = "dev"
  service_name          = "platform-demo-svc"
  image                 = var.image
  cpu                   = "1"
  memory                = "512Mi"
  timeout_seconds       = 30
  concurrency           = 80
  min_instances         = 0
  max_instances         = 3
  ingress               = "INGRESS_TRAFFIC_ALL"
  allow_unauthenticated = false

  env_vars = {
    LOG_LEVEL = "DEBUG"
  }
}

output "service_name" {
  value = module.cloud_run_service.service_name
}

output "service_uri" {
  value = module.cloud_run_service.service_uri
}

output "runtime_service_account_email" {
  value = module.cloud_run_service.runtime_service_account_email
}
