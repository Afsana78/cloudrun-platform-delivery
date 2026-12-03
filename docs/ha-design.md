# High Availability & Load Balancing Design: Two-Region Cloud Run

## 1. Implemented vs. Conceptual Boundary
- **Implemented in this repository:**
  - Stateless HTTP service (`/health`, `/ready`, `/version`) with unit tests (`app/`).
  - Multi-stage non-root `Dockerfile` and `.dockerignore`.
  - Reusable `infra/modules/cloud_run` Terraform module with `dev` and `prod` configurations (`min_instances`, `max_instances`, CPU/memory, concurrency, timeout, ingress, and secret references) plus mocked `terraform test` assertions.
  - Pull request and main-branch GitHub Actions workflows (`.github/workflows/`) with OIDC/WIF placeholders, immutable image reference conventions, plan artifact retention, and `prod` approval/concurrency controls.
  - Incident response runbook (`docs/incident-response.md`).
- **Conceptual design (not deployed live in this exercise):**
  - Live multi-region Cloud Run deployment across two GCP regions.
  - Provisioned global External Application Load Balancer, Serverless Network Endpoint Groups (NEGs), and Cloud Armor security policies.
  - Live regional outage/failover/failback drills and production telemetry baselines.

## 2. Two-Region Architecture & Traffic Flow
- **Entry & Edge Protection:** Clients send requests to a global **External Application Load Balancer** protected by **Cloud Armor** (WAF rules, rate limiting, IP/geo controls, and DDoS protection).
- **Regional Backends:** The load balancer routes traffic via **Serverless NEGs** to Cloud Run services deployed in two regions (for example, `us-central1` as primary and `us-east1` as secondary/active).
- **Routing:**
  - *Active-passive / primary-preferred:* Route traffic primarily to the primary region (`us-central1`) while keeping `us-east1` warm (`min_instances >= 1–2`) so failover capacity is ready without cold starts.
  - *Active-active:* Distribute traffic across both regions based on capacity/latency, shifting load dynamically if one region degrades.
- **Failure Detection & Failover:**
  - Load balancer health checks and regional 5xx/latency error budgets detect regional degradation.
  - Traffic shifts away from the unhealthy regional backend/NEG toward the healthy region.
- **Recovery & Failback:**
  - Once the affected region's health checks recover and root cause is resolved, shift a small percentage of traffic back first (e.g., 10%), verify error rate, latency, and instance scaling, and ramp back gradually rather than snapping 100% of traffic back at once.

## 3. Stateful & External Dependencies Limiting HA
- **Databases & Caches:** Even if Cloud Run is multi-region, a single-region primary database or regional cache/session store can become a bottleneck or single point of failure unless using multi-region/failover-capable storage or clear degraded-mode behavior.
- **External & Downstream APIs:** Third-party APIs or internal services with regional dependencies, strict rate limits, or higher cross-region latency can still cause errors or slower responses during failover.
- **Artifact & Secret Availability:** Container images (Artifact Registry) and secrets (Secret Manager) must be accessible/replicated so the secondary region can scale out independently during a regional issue.

## 4. RTO & RPO Assumptions and Validation Evidence
- **Target RTO (Recovery Time Objective):** ~1–5 minutes for traffic shift to a warm secondary region with pre-provisioned minimum instances (`min_instances >= 1–2`), assuming no manual datastore failover is required.
- **Target RPO (Recovery Point Objective):** Near-zero (`0` or seconds) for the stateless HTTP service itself; any data RPO depends on the replication guarantees of stateful dependencies (synchronous vs. asynchronous replication).
- **Validation Evidence:**
  - Simulated health-check failure or controlled traffic-shift drill logs showing timestamps from detection to traffic cutover.
  - Controlled failback test results (error rates, p95/p99 latency, and instance count).
  - Load/latency test outputs validating warm-instance capacity in the failover region.

## 5. Identity, Secrets, Observability, Rollback & Cost Considerations
- **Identity & Ingress:** Use dedicated runtime service accounts per environment/region with least-privilege IAM. Set Cloud Run `ingress` to `INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER` (and restrict direct invocation) so external traffic goes through the Application Load Balancer and Cloud Armor rather than bypassing edge controls via `*.run.app`.
- **Secrets:** Store sensitive values in Secret Manager and inject via secret references (`secret_key_ref`), never hardcoding secrets in code, workflows, Terraform variables, or state.
- **Observability:** Track per-region and per-revision request count, 4xx/5xx rates, p50/p95/p99 latency, instance counts, and LB/Cloud Armor health and block metrics with structured logs including `region` and `revision_name`.
- **Rollback:** Roll back a bad release by shifting Cloud Run revision traffic to the prior healthy revision or re-deploying the previous immutable image digest/tag across regions.
- **Cost Trade-Offs:** Running two regions with warm `min_instances > 0`, an External Application Load Balancer, and Cloud Armor costs noticeably more than a single scale-to-zero Cloud Run service—trading higher baseline spend for lower tail latency during spikes and regional resilience.
