# 01 — Three tiers explained

```mermaid
flowchart TB
 U[User] --> P[Presentation / Web]
 P --> A[Application / Backend]
 A --> D[(Data / RDS)]
```

- **Presentation:** shows UI, collects user actions; HTML/CSS/JS.
- **Application:** API endpoints, input validation, authorization, business rules.
- **Data:** persistent records, SQL queries, backups and database controls.

Separation helps security, independent scaling, clearer code ownership and deployment. “Three tiers” is logical separation, not necessarily exactly three EC2 machines. Each tier may have multiple instances or managed services.
