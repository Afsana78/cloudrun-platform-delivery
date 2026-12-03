# Incident Response Runbook: Post-Deployment Latency & Intermittent Errors

## Scenario
The CI/CD pipeline succeeds, but the newly deployed Cloud Run revision experiences elevated latency and intermittent errors (e.g., 5xx spikes or timeouts) immediately after rollout.

## 1. First 10–15 Minutes: Evidence Gathering
- **Minutes 0–3 (Impact & Traffic Split):**
  - Check Cloud Run metrics for request count, 4xx/5xx error rate, p50/p95/p99 latency, active instance count, and current traffic split between the new revision and the previous healthy revision.
  - Confirm whether errors are isolated to the new revision or occurring across all revisions.
- **Minutes 3–8 (Logs, Probes & Traces):**
  - Filter Cloud Run and application logs by `revision_name`, HTTP status code, and trace/request IDs to inspect error messages, stack traces, timeouts, and startup/liveness probe failures.
  - Check whether latency spikes align with cold starts (new instances spinning up) or steady-state requests.
- **Minutes 8–15 (Release Diff & Downstream Health):**
  - Diff the new revision against the last-known-good (LKG) revision: container image digest, commit SHA, environment variables, secret references, CPU/memory limits, concurrency, timeout, scaling bounds, and runtime service account IAM bindings.
  - Check downstream dependencies (databases, caches, internal/external APIs) and load balancer/ingress health checks for errors, throttling, or slow responses.

## 2. Separating Failure Hypotheses
- **Application:** Unhandled exceptions, slow code paths, lock/thread contention, memory pressure, or connection pool leaks introduced in the new container image.
- **Configuration:** Missing/malformed non-secret environment variables, bad feature flags, or mismatched timeout/concurrency settings on the new revision.
- **Identity:** Runtime service account missing required IAM permissions (for example, Secret Manager access or calling a downstream service), causing intermittent auth/permission errors on specific routes.
- **Networking:** VPC egress/connector bottlenecks, DNS or firewall/egress issues, or load balancer/ingress misrouting or header problems.
- **Scaling:** `concurrency` set too high for how the service handles concurrent requests, `max_instances` throttling under traffic bursts, or cold starts when `min_instances` is too low.
- **Downstream dependency:** Downstream services or datastores experiencing elevated latency, connection saturation, quotas/429s, or intermittent outages.

## 3. Owners and Information Needed
- **On-Call Platform / DevOps Engineer:**
  - Needs: Revision diff (image digest, commit SHA, env/secret/scaling/ingress config), Cloud Run latency/error/instance metrics, IAM/ingress status, and current traffic percentages.
- **Application Service Owner:**
  - Needs: Error logs and stack traces from the new revision, per-endpoint latency (`/health`, `/ready`, and business routes), and a summary of code/config changes in the release.
- **Dependency / Database / Network Owners (as applicable):**
  - Needs: Downstream error rates, p99 latency, connection pool or rate-limit/quota metrics, and VPC/load-balancer/firewall logs.

## 4. Triggers for Rollback, Traffic Shift, or Continued Investigation
- **Immediate Rollback (Shift 100% traffic back to LKG revision or re-deploy prior digest):**
  - Trigger when the new revision causes a sustained 5xx spike or severe latency breach right after deploy, active user impact is occurring, or root cause is not quickly isolated while traffic is degraded.
- **Gradual Traffic Shift (Canary / Step-Up, e.g., 5%–10% -> 50% -> 100%):**
  - Trigger when a fix or mitigation is applied and you want to verify error rates and tail latency at low volume before routing full traffic.
- **Continued Investigation (with service protected):**
  - Trigger once user traffic is safely back on the LKG revision (or isolated to a tiny controlled canary) and deeper log/trace analysis or non-production reproduction is needed.

## 5. Preserving Evidence While Restoring Service
- Restore service first by shifting traffic back to the LKG revision or deploying the previous known-good immutable image digest.
- Before deleting revisions, rotating short-retention logs, or changing configs further, capture and store:
  - Failing revision name, container image digest, and Git commit SHA
  - Time-stamped error logs, stack traces, and sample failing trace/request IDs
  - Latency and 4xx/5xx metric snapshots and exact times of traffic shifts
  - Configuration/IAM diffs and any observed downstream dependency anomalies

## 6. Preventive Improvement
- **Automated post-deploy health and error/latency gate:** After shifting initial traffic (e.g., 10%) to a new revision, run an automated smoke/synthetic check and evaluate error rate and p99 latency over a short window—automatically reverting traffic to the previous healthy revision if thresholds are exceeded.
