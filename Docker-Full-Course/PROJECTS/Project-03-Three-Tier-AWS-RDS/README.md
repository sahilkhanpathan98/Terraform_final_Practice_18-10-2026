# Project 3 – Frontend + Backend + AWS RDS

## Goal
Frontend and backend containers run on EC2 using Docker Compose. Backend connects to managed AWS RDS MySQL database.

## Architecture

```text
User Browser
     |
     v
EC2 Security Group (HTTP)
     |
     v
Frontend Container
     |
     | Docker private network / API request
     v
Backend Container
     |
     | VPC private route + DB security group
     v
AWS RDS MySQL
```

## Suggested folder structure

```text
Project-03-Three-Tier-AWS-RDS/
├── compose.yaml
├── .env.example
├── .gitignore
├── frontend/
│   ├── Dockerfile
│   └── index.html
└── backend/
    ├── Dockerfile
    ├── app.py
    └── requirements.txt
```

## AWS networking plan

1. Create RDS in a private subnet where practical.
2. RDS Security Group inbound: MySQL 3306 only from the EC2/app Security Group.
3. EC2 Security Group inbound: only required web port from intended clients.
4. Backend uses RDS endpoint, database name, username and password from secure configuration.
5. Do not expose RDS port publicly.

## Environment variables

Copy `.env.example` to `.env` and set actual lab values locally. Never commit `.env`.

## Compose example

```yaml
services:
  backend:
    build: ./backend
    env_file: .env
    networks:
      - app-net

  frontend:
    build: ./frontend
    ports:
      - "8080:80"
    depends_on:
      - backend
    networks:
      - app-net

networks:
  app-net:
    driver: bridge
```

For a real browser-based frontend, configure its API URL so the browser can reach the backend through a published/reverse-proxied endpoint. Compose service DNS names are available to containers on the Compose network, not directly to the user's browser.
