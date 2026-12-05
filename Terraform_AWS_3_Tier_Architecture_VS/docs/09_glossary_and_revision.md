# 09 — Glossary and revision

- **DNS:** maps domain name to endpoint.
- **ALB:** routes HTTP/HTTPS requests to healthy targets.
- **Target Group:** targets plus health-check/routing configuration.
- **EC2:** virtual server.
- **ASG:** maintains/scales EC2 capacity.
- **API:** defined interface/routes used by frontend to request backend work.
- **JSON:** common API payload format.
- **CORS:** browser policy for cross-origin API calls.
- **RDS endpoint:** hostname used by backend DB client.
- **DB driver:** library/protocol client used by backend to connect to database.
- **Security Group:** stateful virtual firewall.
- **NAT Gateway:** outbound internet path for private subnet resources.
- **Secrets Manager:** secure managed secret storage/retrieval.
- **Terraform output:** exposes selected computed resource attributes.

## Interview answer
A 3-tier app separates presentation, application logic and data. The browser loads frontend assets through DNS and a web endpoint. JavaScript calls a backend API over HTTPS using a configured API base URL. Backend validates and processes the request, then connects to private RDS using a server-side DB driver and securely supplied runtime settings. RDS allows database traffic only from the backend tier. Results return RDS → backend → browser.

## Remember
- Browser knows API URL.
- Backend knows RDS endpoint and secret.
- Browser never connects directly to RDS.
- ALB routes; ASG scales; SG controls network access.
- Terraform provisions infrastructure; deployment explicitly wires configuration.
