# 03 — Frontend → Backend

**Connection key:** frontend JavaScript calls a configured API URL over HTTP(S).

```mermaid
flowchart TD
 C[User clicks Login] --> JS[Browser JavaScript]
 JS --> CFG[Read API_BASE_URL]
 CFG --> REQ[POST https://api.example.com/login]
 REQ --> DNS[DNS resolves API domain]
 DNS --> EP[Backend ALB / API endpoint]
 EP --> EC2[Backend EC2]
 EC2 --> ROUTE[Backend /login route]
```

Example `config.js`:
```javascript
window.APP_CONFIG = { API_BASE_URL: "https://api.example.com" };
```

Example request:
```javascript
fetch(`${window.APP_CONFIG.API_BASE_URL}/login`, {
  method: "POST",
  headers: { "Content-Type": "application/json" },
  body: JSON.stringify({ username: "demo", password: "placeholder" })
});
```

- URL identifies API host + route.
- Method says what operation is requested (`GET`, `POST`, etc.).
- Headers carry metadata.
- JSON body carries input.
- Backend application must listen and implement the route.
- If frontend/API origins differ, configure CORS for the intended frontend origin.
- API endpoint must be reachable by browser. A private-only API cannot be called by ordinary public browsers without a permitted path.
- Never put DB credentials or AWS keys in JavaScript.
