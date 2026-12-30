# Module 11 – Docker Security and Production

**Topics:** 134–144

## Is module ka goal

Is module ke end tak aapko concepts samajh aane chahiye aur lab commands khud run karke verify kar paane chahiye.

## Topic checklist

- [ ] 134 Docker group and Linux permissions
- [ ] 135 Docker socket security
- [ ] 136 Root vs non-root container
- [ ] 137 Docker secrets and environment variables
- [ ] 138 Image vulnerability scanning
- [ ] 139 Container CPU and memory limits
- [ ] 140 Docker health checks
- [ ] 141 Restart policies
- [ ] 142 Docker logging and log drivers
- [ ] 143 Docker disk usage and cleanup
- [ ] 144 Docker production best practices

## Concepts – simple explanation

### Docker group

Membership in docker group commonly grants root-equivalent control of host. Add users only when trusted; understand permission implications.

### Docker socket

`/var/run/docker.sock` gives powerful control over daemon. Do not expose/mount it into untrusted containers or public endpoints.

### Root vs non-root

Prefer non-root application user inside container. Root inside a container is not automatically host root, but misconfiguration/capabilities can increase risk.

### Secrets and env

Environment variables are convenient configuration but can be exposed through inspect/process/debug paths. Use Swarm secrets or AWS Secrets Manager for sensitive values.

### Vulnerability scan

Trivy/Docker Scout identify known vulnerabilities in image packages. Define policy for high/critical findings and rebuild with patched dependencies.

### CPU/memory

`--memory=512m`, `--cpus=1` constrain resources. Monitor with `docker stats`; memory limit can lead to OOM kill if exceeded.

### Health checks

Healthcheck tests app responsiveness. `unhealthy` status does not itself guarantee restart; orchestrator/automation must act.

### Restart policies

`no`, `on-failure`, `always`, `unless-stopped` control restart behavior. Restart policy is not a fix for a crashing app.

### Logging

`docker logs`, `--tail`, `-f`; log drivers include json-file, local, journald, syslog, awslogs. Apps should log to stdout/stderr for Docker collection.

### Disk cleanup

`docker system df` checks usage; `docker system prune` cleans unused objects. Inspect volumes before pruning; data loss possible.

### Production best practices

Use trusted pinned images, non-root, least privilege, secrets manager, scan images, limits, healthchecks, restart policies, centralized logs, persistent storage, backups, monitoring and tested rollback.

## Module flow

```text
Build Image -> Scan -> Approve
                  |
                  v
             Deploy Securely
                  |
       +----------+----------+
       |          |          |
    Health      Logs      Limits
       |          |          |
       +----------+----------+
                  |
             Monitor & Recover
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
