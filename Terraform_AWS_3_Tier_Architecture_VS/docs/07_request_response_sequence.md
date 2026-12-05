# 07 — Complete request and response

```mermaid
sequenceDiagram
 actor User
 participant Browser
 participant API as Backend API
 participant DB as RDS
 User->>Browser: Open website
 Browser-->>User: Render frontend
 User->>Browser: Submit form
 Browser->>API: HTTPS POST /login + JSON
 API->>API: Validate input / rules
 API->>DB: SQL via server-side driver
 DB-->>API: Query result
 API->>API: Check result, build response
 API-->>Browser: HTTP status + JSON
 Browser->>Browser: Update page
 Browser-->>User: Show success/error
```

**Forward request:** Browser → API → RDS.  
**Return response:** RDS → Backend → Browser.

Database returns rows to backend, not directly to browser. Backend returns only authorized/safe fields.
