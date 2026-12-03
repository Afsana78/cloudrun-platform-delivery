output "service_name" {
  description = "Deployed Cloud Run service name."
  value       = google_cloud_run_v2_service.this.name
}

output "service_uri" {
  description = "URL endpoint of the Cloud Run service."
  value       = google_cloud_run_v2_service.this.uri
}

output "runtime_service_account_email" {
  description = "Dedicated runtime service account email."
  value       = google_service_account.runtime.email
}
