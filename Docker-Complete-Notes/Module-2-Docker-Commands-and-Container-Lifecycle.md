# Module 2 – Docker Commands and Container Lifecycle

## 1. Image download aur list

```bash
docker pull nginx
docker images
```

- `pull` registry se image download karta hai.
- `images` local machine par available images dikhata hai.

## 2. Container run karna

```bash
docker run nginx
```

`docker run` image se container create karta hai aur uska main process start karta hai.

Background mein run:

```bash
docker run -d --name web1 nginx
```

- `-d` = detached/background mode
- `--name web1` = container ka naam

## 3. Container list

```bash
docker ps
docker ps -a
```

| Command | Meaning |
|---|---|
| `docker ps` | Running containers |
| `docker ps -a` | Running + stopped/exited containers |

## 4. Interactive flags

| Flag | Meaning |
|---|---|
| `-i` | STDIN open rakhta hai |
| `-t` | Terminal/TTY allocate karta hai |
| `-it` | Interactive terminal |
| `-d` | Background |
| `-dt` | Detached + TTY |

Example:

```bash
docker run -it ubuntu bash
```

Container ke andar shell milta hai. `exit` karne par agar shell main process tha toh container stop ho sakta hai.

## 5. `attach` vs `exec`

### `docker attach`

Existing container ke main process ke terminal/session se attach hota hai.

```bash
docker attach container_name
```

### `docker exec`

Running container ke andar ek naya command/process chalata hai.

```bash
docker exec -it web1 sh
docker exec web1 nginx -v
```

**Difference:** `attach` main process ke session se judta hai; `exec` ek additional process start karta hai.

## 6. Ctrl+P, Ctrl+Q

Interactive attached container se:

- `Ctrl + P`, phir `Ctrl + Q` = terminal se detach; container running reh sakta hai.
- `exit` ya `Ctrl + D` = shell/main process exit ho sakta hai; behavior main process par depend karta hai.

## 7. Logs and inspection

```bash
docker logs web1
docker logs -f web1
docker inspect web1
docker stats
docker top web1
```

| Command | Use |
|---|---|
| `logs` | Container process ke logs |
| `logs -f` | Logs live follow |
| `inspect` | Detailed JSON configuration/state |
| `stats` | CPU, memory, network, block I/O usage |
| `top` | Container ke andar running processes |

## 8. Container lifecycle

```mermaid
flowchart TD
    A["docker run"] --> B["Created + Started"]
    B --> C["Running"]
    C -->|"docker stop"| D["Stopped"]
    D -->|"docker start"| C
    C -->|"docker restart"| C
    D -->|"docker rm"| E["Removed"]
```

Commands:

```bash
docker stop web1
docker start web1
docker restart web1
docker rm web1
```

Force remove a running container:

```bash
docker rm -f web1
```

## 9. Remove images

```bash
docker images
docker rmi nginx
```

Agar image kisi existing container ke through use ho rahi hai, toh pehle container ko remove/resolve karna pad sakta hai.

## 10. Main process rule

Container generally tab tak running rehta hai jab tak uska main process (PID 1) running hai.

```bash
docker run -d --name test ubuntu sleep 3600
```

Yahan `sleep 3600` main process hai. Jab ye finish hoga, container exit ho jayega.

## 11. Docker networking and port mapping

Maan lo NGINX container ke andar port `80` par run ho raha hai. Browser/EC2 public IP se access karne ke liye host port ko container port se map karna hota hai.

```bash
docker run -d --name web1 -p 8080:80 nginx
```

- `8080` = EC2 host ka port
- `80` = Container ke andar NGINX ka port
- `-p` = Port publish/map karna

```mermaid
flowchart TD
    B["Browser"] -->|"EC2 Public IP : 8080"| SG["AWS Security Group"]
    SG -->|"Inbound TCP 8080 allowed"| EC2["EC2 Host Port 8080"]
    EC2 -->|"Docker port mapping"| C["Container Port 80"]
    C --> N["NGINX"]
```

Browser URL:

```text
http://<EC2-PUBLIC-IP>:8080
```

AWS Security Group inbound rule mein TCP `8080` allow hona chahiye. Docker port mapping karne se Security Group automatically open nahi hota.

Verify:

```bash
docker ps
curl http://localhost:8080
```

Existing container ka published port mapping generally modify nahi kar sakte. Naya mapping chahiye toh container recreate karo:

```bash
docker rm -f web1
docker run -d --name web1 -p 8081:80 nginx
```

## 12. Module 2 Quick Revision

- `docker run` = container create + start.
- `docker ps` = running containers.
- `docker ps -a` = all containers.
- `exec` = running container ke andar new command.
- `attach` = main process session se attach.
- `stop/start/restart/rm` = lifecycle management.
- `rmi` = image remove.
- `-p HOST_PORT:CONTAINER_PORT` = port mapping.
