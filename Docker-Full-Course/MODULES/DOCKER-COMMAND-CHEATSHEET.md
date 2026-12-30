# Docker Command Cheat Sheet

| Need | Command |
|---|---|
| Client/server version | `docker version` |
| Daemon details | `docker info` |
| Download image | `docker pull nginx` |
| List images | `docker images` |
| Run container | `docker run -d --name web -p 8080:80 nginx` |
| Running containers | `docker ps` |
| All containers | `docker ps -a` |
| Container logs | `docker logs -f web` |
| Enter running container | `docker exec -it web sh` |
| Inspect object | `docker inspect web` |
| Resource usage | `docker stats` |
| Stop/start | `docker stop web` / `docker start web` |
| Remove container | `docker rm web` |
| Remove image | `docker rmi nginx` |
| Build image | `docker build -t app:v1 .` |
| List networks | `docker network ls` |
| List volumes | `docker volume ls` |
| Compose up/down | `docker compose up -d` / `docker compose down` |
| Disk usage | `docker system df` |
| Cleanup unused objects | `docker system prune` |
| Swarm init | `docker swarm init` |
| Swarm service list | `docker service ls` |
| Swarm task placement | `docker service ps SERVICE` |
