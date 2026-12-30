# Module 8 – Docker Compose and Three-Tier Architecture

**Topics:** 96–109

## Is module ka goal

Is module ke end tak aapko concepts samajh aane chahiye aur lab commands khud run karke verify kar paane chahiye.

## Topic checklist

- [ ] 96 Docker Compose introduction
- [ ] 97 YAML fundamentals and indentation
- [ ] 98 docker-compose.yaml project structure
- [ ] 99 services, build, context, image
- [ ] 100 container_name, ports, environment
- [ ] 101 networks and volumes in Compose
- [ ] 102 depends_on and service startup order
- [ ] 103 Health checks and application readiness
- [ ] 104 docker compose up, down, ps, logs
- [ ] 105 Frontend + Backend + Database architecture
- [ ] 106 AWS RDS connection from backend
- [ ] 107 Environment variables and secret handling
- [ ] 108 Three-tier book management application
- [ ] 109 Compose troubleshooting and service connectivity

## Concepts – simple explanation

### Compose

Docker Compose defines and runs a multi-container application from a YAML file.

### YAML

Indentation defines nesting. Use spaces, not tabs; keep service keys aligned.

### Compose project

Common file: `compose.yaml` or `docker-compose.yaml`; contains services, networks, volumes and configuration.

### services/build/context/image

`services` lists app components; `build.context` selects build directory; `image` selects image name/tag.

### container_name/ports/environment

`container_name` sets fixed name (can limit scaling); `ports` publishes host:container; `environment` passes configuration.

### networks/volumes

Compose creates project network by default. Named volumes persist data across container recreation.

### depends_on

Controls startup/dependency ordering, but basic depends_on alone does not guarantee app is ready. Use healthcheck/condition where supported.

### Health/readiness

Healthcheck tests service health. Backend should retry DB connections or wait for DB readiness.

### Compose commands

`docker compose up -d`, `down`, `ps`, `logs -f`, `build` manage the project.

### Three-tier

Frontend handles UI, backend handles business/API logic, database stores data. Keep DB private and expose only needed ports.

### AWS RDS

Backend connects to RDS endpoint on DB port through VPC networking, route tables and Security Groups. Do not put RDS credentials in source.

### Secrets

Use environment variables for non-secret config; use secrets manager or supported secret mechanism for passwords/tokens. `.env` should not be committed.

### Book app

A practical project joins frontend, backend and database/RDS with service config, networking, health checks and persistent data.

### Troubleshooting

Check `docker compose ps`, logs, network, service DNS name, port, env values, DB readiness and health status.

## Module flow

```text
Browser
  |
  v
Frontend
  |
  v
Backend API
  |
  v
MySQL / AWS RDS
```

## Practice / self-check

1. Har command ko pehle test environment mein run karein.
2. Command ke baad `docker ps -a`, `docker images`, `docker inspect` ya relevant verify command chalayein.
3. Error aaye toh pehle exact error aur logs padhein; bina samjhe cleanup/delete command na chalayein.
4. Apne notes mein command, expected output aur actual output likhein.

## Revision

- Concept ka purpose ek sentence mein bolkar samjhayen.
- Us concept ka ek practical command/configuration likhein.
- Batayein ki ye pichhle module ke concept se kaise connected hai.
