## Repository Structure
.
├── .github/workflows/
│   ├── deploy.yml                  # Build-once & promote workflow (dev -> prod)
│   └── pr.yml                      # PR checks: lint, unit tests, image build/scan, Terraform checks
├── app/
│   ├── main.py                     # Stateless HTTP service (/health, /ready, /version)
│   ├── requirements.txt            # Python dependencies
│   └── test_main.py                # Endpoint unit tests
├── docs/
│   ├── ha-design.md                # Conceptual two-region Cloud Run + ALB + Cloud Armor HA design
│   └── incident-response.md        # Post-deployment latency & error runbook
├── evidence/                       # Captured local test & Terraform outputs
├── infra/
│   ├── envs/
│   │   ├── dev/main.tf             # Dev environment wrapper
│   │   └── prod/main.tf            # Prod environment wrapper
│   └── modules/cloud_run/
│       ├── main.tf                 # Cloud Run v2 service, runtime SA, secret refs, ingress/IAM
│       ├── outputs.tf              # Service name, URI, and runtime SA email outputs
│       ├── tests/
│       │   └── cloud_run.tftest.hcl # Mocked Terraform tests (dev & prod)
│       ├── variables.tf            # Configurable module inputs
│       └── versions.tf             # Pinned Terraform & Google provider versions
├── .dockerignore
├── Dockerfile                      # Multi-stage, non-root runtime container on port 8080
└── README.md# cloudrun-platform-delivery
Containerized HTTP service delivery pattern for Google Cloud Run using Terraform, GitHub Actions, incident response runbook, and HA design.
