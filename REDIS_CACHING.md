## ⚡ Application Performance: Redis Caching
*   **Objective:** Reduce database load and improve API response times by implementing an in-memory caching layer.
*   **Implementation:**
    1. Deployed a standalone Redis instance via Helm.
    2. Modified the Flask application to check Redis before querying PostgreSQL.
    3. Configured a 60-second Time-To-Live (TTL) for cached data.
    4. Rebuilt the Docker image (`v2.0.0`) and deployed it via ArgoCD.
*   **Result:** Successfully demonstrated that the first API request hits the database (`"source": "database"`), while subsequent requests are served instantly from Redis (`"source": "cache"`), significantly reducing database load.
