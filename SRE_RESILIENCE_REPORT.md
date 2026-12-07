# Project: Elastic Resilience & FinOps (Kubernetes Autoscaling)
**Author:** Nehal Akhtar
**Date:** [Insert Today's Date]
**Status:** In Progress

## 1. Executive Summary & Objective
**The Problem:** Traditional deployments use a static number of pods. If a traffic spike occurs, the app crashes due to resource exhaustion. Conversely, if we over-provision pods permanently for a spike, we waste money (FinOps) during low-traffic periods.
**The Solution:** Implement Horizontal Pod Autoscaling (HPA) utilizing the Kubernetes Metrics Server. We will validate this setup using K6 load testing to simulate a massive traffic spike, observe the dynamic scaling behavior in Grafana, and document the architectural lessons learned.

## 2. Architecture & Core Concepts
Before executing, we must understand the tools and terminology:
*   **Metrics Server:** The "eyes" of Kubernetes. It collects CPU/Memory data from the kubelet on each node and exposes it to the Kubernetes API.
*   **HPA (Horizontal Pod Autoscaler):** The "brain". It periodically queries the Metrics Server. If the average CPU utilization across pods exceeds the target threshold, it increases the number of replicas in the Deployment.
*   **K6:** The "attacker". An open-source, developer-centric load testing tool used to simulate virtual users (VUs) hitting the application concurrently.
*   **The "Requests vs. Limits" Rule:** HPA calculates scaling based on the percentage of CPU **requests**, not limits. If a pod requests `100m` (0.1 CPU core) and uses `50m`, its utilization is 50%. If an HPA targets 50% utilization, it will scale when the pod uses more than `50m`.

## 3. Prerequisites (Completed in Earlier Phases)
*   Running Kind Kubernetes cluster.
*   Flask application deployed via Helm & ArgoCD (Project Phoenix).
*   Prometheus and Grafana installed and scraping metrics.

## 4. Step-by-Step Execution Plan

### Phase 1: The "Eyes" (Metrics Server Installation)
**Objective:** Enable Kubernetes to read CPU and Memory metrics from nodes and pods.
**Concept:** By default, K8s doesn't track resource usage. Without this, the HPA cannot function.
**Commands:**
```bash
# Install Metrics Server
kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml

# Patch for Kind Cluster (Kind uses self-signed certs, so we bypass TLS verification for the metrics API)
kubectl patch deployment metrics-server -n kube-system --type='json' -p='[{"op": "add", "path": "/spec/template/spec/containers/0/args/-", "value": "--kubelet-insecure-tls"}]'


Result: Metrics Server successfully installed and patched with --kubelet-insecure-tls. kubectl top nodes confirmed the cluster is successfully reporting CPU (5%) and Memory (51%) utilization.

Result: Added CPU Requests (100m) and Limits (200m) to the Helm chart. Verified via kubectl describe pod that the limits are active. This provides the necessary baseline for HPA to calculate utilization percentages

Result: Deployed the HPA with a minimum of 2 and maximum of 10 replicas, targeting 50% CPU utilization. Verified via kubectl get hpa that the target percentage is successfully being calculated by the Metrics Server.


### Phase 4: Load Testing with K6
*   **Objective:** Simulate 200 concurrent users.
*   **Commands Run:** `k6 run load-test.js`
*   **Result:** K6 successfully simulated a traffic spike up to 200 Virtual Users (VUs) over 2 minutes. The HPA detected the CPU spike and dynamically scaled the Flask deployment from 2 replicas to a maximum of 10 replicas. 

### Phase 5: Observability & FinOps Proof
*   **Result:** 
    *   **Zero Downtime:** The application processed 5,126 requests with a **0.00% failure rate**. 
    *   **FinOps:** After the load test concluded, the CPU utilization dropped back to baseline. The HPA entered its 5-minute cooldown period and successfully scaled the deployment back down to the minimum of 2 replicas, ensuring we only pay for compute when it is actually needed.

Policy as Code (Kyverno):
Implemented Kyverno as an admission controller to enforce Kubernetes best practices. Created a ValidatingPolicy using CEL (Common Expression Language) to reject any Deployment using the :latest image tag. Tested the policy by attempting a kubectl set image command with the :latest tag, which was successfully intercepted and blocked by the Kyverno webhook. This demonstrates a "Shift-Left Security" approach, automating guardrails directly into the cluster API.

### SLO & Error Budget Dashboard (Grafana)
*   **Objective:** Monitor user-centric reliability (SLOs) rather than just infrastructure metrics.
*   **Implementation:** Built a Grafana Stat panel using PromQL: `sum(flask_http_request_total{status="200"}) / sum(flask_http_request_total)`. 
*   **Configuration:** Set the threshold to turn Red if the success rate drops below 99%, and Green if it is above 99%.
*   **Validation:** 
    1. Initially, the panel showed Red (66.7%) due to 404 errors burning the Error Budget.
    2. Generated 20 successful requests, which healed the Error Budget and turned the panel Green.
    3. Simulated a production outage by scaling the PostgreSQL database to 0. The panel correctly detected the HTTP 500 errors, plummeted below 99%, and turned Red, proving the alerting mechanism works.
