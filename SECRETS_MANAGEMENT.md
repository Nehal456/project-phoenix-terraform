## 🔐 Zero-Trust Secrets Management (HashiCorp Vault)
*   **Objective:** Eliminate hardcoded database passwords from Git and Helm charts.
*   **Implementation:** 
    1. Deployed HashiCorp Vault to store the PostgreSQL password at `secret/db-credentials`.
    2. Installed the External Secrets Operator (ESO).
    3. Configured a `ClusterSecretStore` to authenticate ESO with Vault.
    4. Created an `ExternalSecret` to sync the Vault password into a Kubernetes secret (`flask-db-secret`).
    5. Updated the Flask deployment to inject the password via `secretKeyRef`.
*   **Result:** Successfully verified via `kubectl exec` that the application is receiving the password (`supersecretpassword`) from Vault at runtime. No plaintext secrets exist in version control.
