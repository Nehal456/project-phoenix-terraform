# Project Name: [e.g., Project Phoenix - GitOps & DevSecOps Pipeline]
**Date Initiated:** 12/01/2026
**Status:** [In Progress/ Maintenance]

## 1. Project Overview
*   **Objective:** [What is the business goal of this project? e.g., To build a fully automated, zero-downtime deployment pipeline for a multi-tier application.]
*   **Architecture:** [Briefly describe how the pieces connect. e.g., Terraform provisions the cluster -> GitHub Actions builds & scans the image -> ArgoCD pulls from Git -> Kubernetes orchestrates -> Prometheus monitors.]
*   **Tech Stack:** [List all tools used. e.g., Terraform, AWS, Kubernetes, Helm, ArgoCD, GitHub Actions, Trivy, Prometheus, Grafana]

## 2. Implementation Steps (High Level)
*   **Phase 1: Infrastructure:** Provisioned a Kind Cluster using Terraform and custom Helm charts.
*   **Phase 2: CI/CD:** Built a GitHub Actions pipeline to build and push Docker images.
*   **Phase 3: DevSecOps:** Integrated Trivy vulnerability scanning.
*   **Phase 4: GitOps:** Installed ArgoCD and configured automatic sync.
*   **Phase 5: Observability:** Deployed Prometheus and Grafana via Helm.

## 3. 🚨 Troubleshooting & Error Log (The "War Stories")
*Document every major error you faced and how you solved it. This is what interviewers care about most.*

### Issue 1: [e.g., YAML Syntax Error in GitHub Actions]
*   **Symptom:** Pipeline failed with `Invalid workflow file: You have an error in your yaml syntax`.
*   **Root Cause:** A copy-paste error caused a line break in the `docker login` command.
*   **Resolution:** Replaced the long CLI command with the official `docker/login-action` to avoid formatting issues.

### Issue 2: [e.g., ContainerImagePullBackOff]
*   **Symptom:** ArgoCD showed a red pod with `ImagePullBackOff`. `kubectl logs` returned a `BadRequest` error.
*   **Root Cause:** The Helm chart was updated to point to a Docker image tag (`broken-tag-v1`) that did not exist in the registry.
*   **Resolution:** Reverted the image tag in Git back to `latest`, pushed the fix, and triggered an ArgoCD sync to self-heal the cluster.

### Issue 3: [e.g., Prometheus Not Scraping Application Metrics]
*   **Symptom:** Prometheus targets page did not show `kubernetes-pods`, and Grafana dashboard showed "No data".
*   **Root Cause:** The Flask application pods were missing the `prometheus.io/scrape: "true"` annotations, so Prometheus was ignoring them.
*   **Resolution:** Added the annotations to `app.yaml`, pushed to Git, and allowed ArgoCD to recreate the pods. Confirmed the target was UP and used `sum(flask_http_request_total)` in Grafana to aggregate metrics across replicas.

## 4. Lessons Learned & Interview Q&A
*   **Q: What did you learn about this project?**
    *   *A: [e.g., I learned that GitOps is safer than push-based deployments because the cluster self-heals if someone manually deletes a pod.]*
*   **Q: What would you do differently in production?**
    *   *A: [e.g., Instead of running Kind locally, I would provision a real AWS EKS cluster with Terraform using private subnets and a NAT gateway for security.]*

## 5. How to Run This Project (Runbook)
*   Step 1: `git clone <repo>`
*   Step 2: `cd <repo>`
*   Step 3: `terraform apply`
*   Step 4: `helm install ...`
*   Step 5: Access the app at `http://localhost:8081`
