# 06 — Security groups and network

```mermaid
flowchart LR
 I((Internet)) -->|HTTPS 443| W[Web ALB SG]
 W -->|Web listener target port| F[Frontend SG]
 F -->|Approved API path| A[Backend/API SG]
 A -->|DB port only| D[Database SG]
 D --> R[(Private RDS)]
```

Illustrative intent:
- Public ALB: HTTPS 443 from intended users; optional HTTP 80 redirect.
- Frontend targets: inbound only from Web ALB SG.
- Backend targets: inbound only from approved backend ALB or proxy/caller SG.
- RDS: inbound MySQL 3306 or PostgreSQL 5432 only from backend SG.
- RDS should not be publicly accessible in this design.

Security Groups are stateful network firewalls. They do not replace app authentication, CORS, API routes or database permissions.

NAT Gateway allows private resources to initiate outbound internet connections when routes are configured. It is not the frontend/backend connection and does not enable unsolicited inbound access.
