# 04 — Backend → RDS

```mermaid
sequenceDiagram
 participant Browser
 participant API as Backend API
 participant Driver as DB driver
 participant RDS as Amazon RDS
 Browser->>API: HTTPS API request
 API->>API: Validate + business logic
 API->>Driver: Read runtime DB settings
 Driver->>RDS: Connect endpoint:port
 API->>RDS: Parameterized SQL
 RDS-->>API: Rows / status
 API-->>Browser: HTTP JSON response
```

Backend runtime needs `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER`, and secret password/secret reference. Example MySQL port is 3306; PostgreSQL commonly 5432.

Network:
- RDS is in private DB subnets.
- RDS SG inbound database port source is Backend/App SG only.
- Backend has route/network reachability and required egress.
- Use least-privilege DB user and TLS as appropriate.
- Secrets Manager or approved secret store is preferred for credentials.

Browser does **not** connect directly to RDS. Backend mediates access, applies rules and keeps credentials server-side.
