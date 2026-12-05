# 05 — Where values are placed and passed

```mermaid
flowchart TD
 TF[Terraform provisions resources] -->|Web ALB DNS output| DNS[DNS record]
 TF -->|API domain/output| PIPE[Deployment pipeline/config]
 PIPE -->|Public API_BASE_URL| FE[Frontend config.js]
 RDS[AWS RDS] -->|Endpoint output| RT[Backend runtime config]
 SM[Secrets Manager] -->|DB secret securely| RT
 FE -->|HTTPS API request| BE[Backend API]
 RT -->|DB driver connection| RDS
```

### Frontend
`API_BASE_URL` is public configuration. Example `https://api.example.com`. It may be injected at build/deploy time or placed in a generated config file.

### Backend
DB endpoint, port, DB name, user and password/secret reference are server-side runtime settings. Do not commit real `.env` files.

### Terraform
Terraform outputs can expose ALB DNS/RDS endpoint. They do not automatically populate app files. Explicitly wire outputs through CI/CD, templates, deployment scripts, runtime env vars, or secret retrieval.

### Values map
| Value | Consumer |
|---|---|
| `www` domain / Web ALB DNS | Browser and DNS |
| `API_BASE_URL` | Frontend JavaScript |
| `DB_HOST` endpoint | Backend DB driver |
| `DB_PORT` | Backend DB driver |
| `DB_NAME`, `DB_USER` | Backend DB driver |
| `DB_PASSWORD`/secret ARN | Backend runtime securely |
| Security group IDs | Terraform network rules |
