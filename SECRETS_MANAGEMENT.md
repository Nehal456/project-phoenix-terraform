## 🔐 Zero-Trust Secrets Management (HashiCorp Vault)
*   **Objective:** Eliminate hardcoded database passwords from Git and Helm charts.
*   **Implementation:** 
    1. Deployed HashiCorp Vault to store the PostgreSQL password at `secret/db-credentials`.
    2. Installed the External Secrets Operator (ESO).
    3. Configured a `ClusterSecretStore` to authenticate ESO with Vault.
    4. Created an `ExternalSecret` to sync the Vault password into a Kubernetes secret (`flask-db-secret`).
    5. Updated the Flask deployment to inject the password via `secretKeyRef`.
*   **Result:** Successfully verified via `kubectl exec` that the application is receiving the password (`supersecretpassword`) from Vault at runtime. No plaintext secrets exist in version control.

## 🔐 DevSecOps: Zero-Trust Secrets Management
**Objective:** Eliminate hardcoded database passwords from Git and Helm charts.

**Implementation:**
1. Deployed **HashiCorp Vault** in Dev Mode to act as the centralized, secure vault.
2. Stored the PostgreSQL password at the path `secret/db-credentials`.
3. Installed the **External Secrets Operator (ESO)** to bridge Vault and Kubernetes.
4. Configured a `ClusterSecretStore` to authenticate ESO with Vault.
5. Created an `ExternalSecret` to fetch the password and sync it into a native Kubernetes secret (`flask-db-secret`).
6. Updated the Flask deployment to inject the password via `secretKeyRef`.

**Result:** Successfully achieved a Zero-Trust architecture. The application receives the password (`supersecretpassword`) dynamically from Vault at runtime. No plaintext secrets exist in version control, and the deployment is fully managed by ArgoCD and secured by Kyverno.y

