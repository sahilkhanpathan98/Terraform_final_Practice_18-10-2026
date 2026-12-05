# 08 — Terraform's role

Terraform commonly creates VPC/subnets/routes, IGW/NAT, security groups, ALBs/listeners/target groups, launch templates, ASGs, RDS subnet group/instance, DNS records and outputs.

Terraform does not execute every user API request, implement backend routes, or automatically inject output values into application files unless a deliberate template/deployment workflow is created.

```mermaid
flowchart LR
 TF[Terraform] -->|ALB DNS output| DNS[DNS]
 TF -->|RDS endpoint output| Deploy[Backend deployment config]
 Secrets[Secrets Manager] --> Deploy
 DNS --> Browser[Browser]
 Browser -->|API URL configured in frontend| API[Backend]
 Deploy -->|DB settings at runtime| RDS[(RDS)]
 API --> RDS
```

Protect Terraform state: it may contain sensitive values. Prefer IAM roles and secret manager rather than hard-coded passwords.
