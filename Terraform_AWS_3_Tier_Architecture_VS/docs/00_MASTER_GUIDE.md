# AWS 3-Tier Architecture — Master Guide

## What is it?
A 3-tier application separates:
1. **Presentation/Web tier** — UI, HTML, CSS, JavaScript.
2. **Application/Backend tier** — API routes, validation, business logic.
3. **Data tier** — database persistence, here Amazon RDS.

## High-level flow
```mermaid
flowchart TD
 U[User / Browser] -->|HTTPS website| DNS[DNS / Route 53]
 DNS --> W[Public Web ALB]
 W --> FE[Frontend EC2 / Web Tier]
 FE -->|HTML CSS JS| B[Browser renders UI]
 B -->|HTTPS API request| API[Backend ALB / API endpoint]
 API --> BE[Backend EC2 / App Tier]
 BE -->|DB driver + private DB port| RDS[(Amazon RDS)]
 RDS -->|Query result| BE
 BE -->|HTTP JSON response| B
```

### Diagram explanation
- Browser first downloads the frontend assets from the web tier.
- JavaScript runs in the browser. On a user action it sends an HTTP(S) API request.
- Backend receives the API request, validates it and applies business logic.
- Backend uses a database driver and server-side configuration to connect to RDS.
- Results return RDS → backend → browser. Browser updates the page.

**Never connect browser JavaScript directly to RDS or place database credentials in frontend files.**

## Parts and roles

| Part | Role |
|---|---|
| DNS | Resolves `www.example.com` or `api.example.com` to the configured endpoint |
| Web ALB | Routes public HTTP/HTTPS traffic to healthy frontend targets |
| Frontend EC2 | Serves UI assets or rendered pages |
| Browser JavaScript | Sends API requests to the backend URL |
| Backend ALB/API endpoint | Routes API traffic to backend targets; ALB is optional depending on design |
| Backend EC2 | API, authentication, validation, business logic |
| DB driver | Opens database protocol connection from backend |
| RDS | Stores and queries persistent data |
| Security Groups | Permit only intended network flows |
| ASG | Maintains/scales EC2 capacity; does not route requests itself |
| NAT Gateway | Allows private instances to initiate outbound internet access; not an inbound connector |

## How tiers connect
### User → Frontend
1. User enters website domain.
2. DNS maps it to public web endpoint (often ALB).
3. Browser establishes HTTPS.
4. ALB forwards to healthy frontend target.
5. Frontend returns HTML/CSS/JS.
6. Browser renders website.

### Frontend → Backend
1. User clicks Login/Search/Save.
2. Browser JavaScript reads input.
3. JavaScript calls configured API base URL, e.g. `https://api.example.com/login`.
4. DNS resolves API domain to its endpoint.
5. API endpoint routes request to backend application.
6. Backend route receives method, headers and JSON body.
7. If origins differ, configure appropriate CORS response headers; CORS is not authentication.

### Backend → RDS
1. Backend reads DB host, port, database, user and secret from server-side runtime config/secret store.
2. DB driver connects to RDS DNS endpoint (MySQL commonly 3306; PostgreSQL commonly 5432).
3. RDS SG allows DB port only from backend SG.
4. Backend runs parameterized SQL.
5. RDS returns result to backend.
6. Backend sends safe HTTP response to browser.

## Values: where do they come from?
| Value | Origin | Where used | Public? |
|---|---|---|---|
| Web ALB DNS | AWS ALB/Terraform output | DNS record | Yes |
| Frontend domain | DNS setup | Browser address | Yes |
| API base URL | API domain + deployment config | Frontend `config.js` or build config | Public/non-secret |
| RDS endpoint | RDS/Terraform output | Backend runtime only | Never bundle into frontend |
| DB name/port | DB setup | Backend runtime | Server-side |
| DB username/password | Secure provisioning/Secrets Manager | Backend runtime | Secret; do not commit |
| SG IDs | AWS/Terraform | Network rules | Infrastructure metadata |

**Terraform outputs do not automatically edit JavaScript or `.env` files.** A CI/CD pipeline, template, deployment script, runtime environment variable, or Secrets Manager integration must explicitly pass the values.

## Security overview
```mermaid
flowchart LR
 Internet((Internet)) -->|443| WSG[Web ALB SG]
 WSG -->|Web target port| WSG2[Web EC2 SG]
 WSG2 -->|Allowed API path| ASG[Backend/API SG]
 ASG -->|3306 MySQL or 5432 PostgreSQL| DSG[DB SG]
 DSG --> RDS[(Private RDS)]
```
Adapt source security groups to actual topology. Typical intent:
- Web ALB accepts HTTPS from users.
- Web targets accept traffic only from Web ALB SG.
- Backend targets accept API traffic only from approved API caller/ALB SG.
- RDS accepts DB port only from backend SG.
- Keep RDS private.
- NAT is for outbound initiated traffic, not unsolicited inbound.

## Login request/response
```mermaid
sequenceDiagram
 actor User
 participant Browser as Frontend Browser
 participant API as Backend API
 participant DB as RDS
 User->>Browser: Enter login details
 Browser->>API: POST /login (HTTPS JSON)
 API->>API: Validate request
 API->>DB: Parameterized query
 DB-->>API: User record / result
 API->>API: Verify password hash
 API-->>Browser: HTTP status + JSON
 Browser-->>User: Show result
```
Do not store plaintext passwords; use established password hashing and session/token practices.

## Common misunderstandings
- ALB routes requests; it is not application code.
- ASG maintains EC2 capacity; it is not a load balancer.
- Security Groups permit network traffic; they do not implement API routes.
- Browser knows API URL; backend knows DB endpoint and credentials.
- RDS does not need to know frontend URL.
- Terraform creates infrastructure; app code/runtime makes HTTP and DB connections.
- Two RDS icons do not automatically mean two writable DBs; Multi-AZ commonly represents primary/standby.

## Study sequence
Read docs 01 through 09 in order. Then inspect `examples/`.
