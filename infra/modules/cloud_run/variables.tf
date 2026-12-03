variable "project_id" {
  description = "GCP project ID where resources are created."
  type        = string
}

variable "region" {
  description = "GCP region for the Cloud Run service."
  type        = string
}

variable "environment" {
  description = "Deployment environment name (e.g., dev, prod)."
  type        = string
}

variable "service_name" {
  description = "Name of the Cloud Run service."
  type        = string
}

variable "image" {
  description = "Container image reference (preferably pinned by tag or digest)."
  type        = string
}

variable "container_port" {
  description = "Container port exposed by the HTTP service."
  type        = number
  default     = 8080
}

variable "cpu" {
  description = "CPU allocation per container instance (e.g., '1', '2')."
  type        = string
  default     = "1"
}

variable "memory" {
  description = "Memory allocation per container instance (e.g., '512Mi', '1Gi')."
  type        = string
  default     = "512Mi"
}

variable "timeout_seconds" {
  description = "Request timeout in seconds."
  type        = number
  default     = 30
}

variable "concurrency" {
  description = "Maximum concurrent requests per container instance."
  type        = number
  default     = 80
}

variable "min_instances" {
  description = "Minimum number of instances kept warm."
  type        = number
  default     = 0
}

variable "max_instances" {
  description = "Maximum number of instances for autoscaling."
  type        = number
  default     = 10
}

variable "ingress" {
  description = "Ingress setting for Cloud Run (e.g., INGRESS_TRAFFIC_ALL, INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER)."
  type        = string
  default     = "INGRESS_TRAFFIC_ALL"
}

variable "allow_unauthenticated" {
  description = "Whether unauthenticated invocations are allowed (false in prod when requiring IAM or LB/IAP)."
  type        = bool
  default     = false
}

variable "env_vars" {
  description = "Non-sensitive environment variables passed to the container."
  type        = map(string)
  default     = {}
}

variable "secret_env_vars" {
  description = "Map of env var name to Secret Manager secret ID and version (no secret values)."
  type = map(object({
    secret  = string
    version = string
  }))
  default = {}
}
