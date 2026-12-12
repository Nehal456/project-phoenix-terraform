## 💥 Chaos Engineering & Resilience Testing
*   **Objective:** Validate the high availability and self-healing capabilities of the Kubernetes cluster by intentionally injecting failures.
*   **Implementation:** 
    1. Installed **Chaos Mesh** to orchestrate controlled chaos experiments.
    2. Deployed a `Schedule` (using `PodChaos`) to randomly kill Flask application pods every 30 seconds.
    3. **Result:** Observed the terminal logs in real-time. While one pod was `Terminating`, Kubernetes immediately spun up a replacement pod (`Pending` -> `Running`). At no point was the application unavailable, proving a **zero-downtime, self-healing architecture**.
*   **Troubleshooting:** Encountered a webhook `connection refused` error because the `chaos-controller-manager` had been OOMKilled due to local memory constraints. Resolved by scaling down non-essential monitoring components, reinstalling Chaos Mesh, and successfully running the experiment.
