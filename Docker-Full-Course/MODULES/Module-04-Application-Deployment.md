# Module 4 – Application Deployment Using Dockerfile

**Topics:** 52–60

## Is module ka goal

Is module ke end tak aapko concepts samajh aane chahiye aur lab commands khud run karke verify kar paane chahiye.

## Topic checklist

- [ ] 52 Python Flask application deployment
- [ ] 53 requirements.txt and dependencies
- [ ] 54 Dockerfile for Python application
- [ ] 55 Application binding – 0.0.0.0 vs 127.0.0.1
- [ ] 56 Docker port mapping – -p HOST:CONTAINER
- [ ] 57 Nginx container deployment
- [ ] 58 Docker CMD inheritance from base image
- [ ] 59 Container main process – PID 1
- [ ] 60 Container exit reasons and restart policies

## Concepts – simple explanation

### Flask deployment

Python Flask app, dependencies aur Dockerfile package karke image banao; container port ko host port se publish karo.

### requirements.txt

Python dependencies aur versions list karta hai. `pip install -r requirements.txt` build mein dependencies install karta hai.

### Flask Dockerfile

Typical sequence: `FROM python:3.12-slim`, `WORKDIR /app`, copy requirements, install, copy app, non-root user, `CMD`.

### 0.0.0.0 vs 127.0.0.1

127.0.0.1 sirf loopback interface par listen karta hai. Containerized app ko container network interfaces par accessible karne ke liye often `0.0.0.0` bind karna hota hai.

### Port mapping

`-p 8080:5000` means host port 8080 forwards to container port 5000. Security Group/firewall must also allow the host port.

### Nginx container

`docker run -d --name web -p 8080:80 nginx`; browser uses host:8080, Nginx listens inside container on 80.

### CMD inheritance

Base image may define CMD. A child Dockerfile CMD generally replaces inherited CMD; inspect official image docs and `docker image inspect`.

### PID 1

Container lifecycle is tied to its main process. If PID 1 exits, container exits. Use correct foreground process and signal handling.

### Exit and restart

Container can exit because main process completed, crashed, was killed, or was stopped. Restart policy may restart it, but does not fix application errors.

## Module flow

```text
Source Code + requirements.txt
             |
             v
          Dockerfile
             |
             v
         Docker Image
             |
             v
   docker run -p HOST:APP
             |
             v
       Browser / Client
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
