# 02 — User → Frontend

```mermaid
sequenceDiagram
 actor User
 participant DNS as DNS
 participant ALB as Public Web ALB
 participant Web as Frontend target
 User->>DNS: Open www.example.com
 DNS-->>User: Endpoint address
 User->>ALB: HTTPS request
 ALB->>Web: Forward to healthy target
 Web-->>User: HTML/CSS/JS
 User->>User: Browser renders page
```

1. User enters domain.
2. DNS record points domain to web endpoint/ALB.
3. Browser connects over HTTPS.
4. ALB listener forwards to target group.
5. Target group sends request to healthy frontend.
6. Frontend returns page/assets.

Files often involved: `index.html` structure, `style.css` presentation, `app.js` browser behavior, `config.js` public API URL. ALB routes traffic; it does not create website code.
