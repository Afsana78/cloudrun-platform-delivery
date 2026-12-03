mock_provider "google" {}

run "dev_defaults_and_non_secret_config" {
  command = plan

  variables {
    project_id            = "example-dev-project"
    region                = "us-central1"
    environment           = "dev"
    service_name          = "platform-demo-svc"
    image                 = "us-central1-docker.pkg.dev/example-dev-project/apps/demo@sha256:0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef"
    min_instances         = 0
    max_instances         = 3
    allow_unauthenticated = false
  }

  assert {
    condition     = google_cloud_run_v2_service.this.template[0].scaling[0].min_instance_count == 0
    error_message = "Expected dev min_instance_count to be 0."
  }

  assert {
    condition     = length(google_cloud_run_v2_service_iam_member.public_invoker) == 0
    error_message = "Expected no allUsers invoker binding when allow_unauthenticated is false."
  }
}

run "prod_high_scale_and_lb_ingress" {
  command = plan

  variables {
    project_id            = "example-prod-project"
    region                = "us-central1"
    environment           = "prod"
    service_name          = "platform-demo-svc"
    image                 = "us-central1-docker.pkg.dev/example-prod-project/apps/demo@sha256:fedcba9876543210fedcba9876543210fedcba9876543210fedcba9876543210"
    cpu                   = "2"
    memory                = "1Gi"
    min_instances         = 2
    max_instances         = 20
    ingress               = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    allow_unauthenticated = false
  }

  assert {
    condition     = google_cloud_run_v2_service.this.template[0].scaling[0].min_instance_count == 2
    error_message = "Expected prod min_instance_count to be at least 2 for warm capacity."
  }

  assert {
    condition     = google_cloud_run_v2_service.this.ingress == "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    error_message = "Expected ingress to restrict direct access to internal load balancer."
  }
}
