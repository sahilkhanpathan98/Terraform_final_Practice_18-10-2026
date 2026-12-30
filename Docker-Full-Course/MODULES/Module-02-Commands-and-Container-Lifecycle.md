# Module 2 – Docker Commands and Container Lifecycle

**Topics:** 12–30

## Is module ka goal

Is module ke end tak aapko concepts samajh aane chahiye aur lab commands khud run karke verify kar paane chahiye.

## Topic checklist

- [ ] 12 docker version and docker info
- [ ] 13 docker pull – Download image
- [ ] 14 docker images – List images
- [ ] 15 docker run – Create and start container
- [ ] 16 docker create vs docker run
- [ ] 17 docker ps vs docker ps -a
- [ ] 18 Container ID, name and status
- [ ] 19 -d – Detached mode
- [ ] 20 -i – Interactive mode
- [ ] 21 -t – TTY / Virtual terminal
- [ ] 22 -it vs -dt
- [ ] 23 docker exec vs docker run
- [ ] 24 docker attach and Ctrl + P, Ctrl + Q
- [ ] 25 exit vs Ctrl + C
- [ ] 26 docker stop, start, restart, kill
- [ ] 27 docker rm and docker rm -f
- [ ] 28 docker container prune
- [ ] 29 docker rmi and image cleanup
- [ ] 30 docker inspect, logs, stats, top

## Concepts – simple explanation

### version / info

`docker version` client/server versions dikhata hai; `docker info` daemon configuration, storage driver, resources aur Swarm status jaisi details deta hai.

### pull / images

`docker pull nginx` image download karta hai. `docker images` local images list karta hai.

### run

`docker run` image se container create karke start karta hai. Example: `docker run -d --name web -p 8080:80 nginx`. `-d` background; `-p` host:container port mapping.

### create vs run

`docker create` container banata hai par start nahi karta. `docker run` create + start karta hai.

### ps vs ps -a

`docker ps` running containers; `docker ps -a` running aur stopped/exited containers.

### ID, name, status

Container ID unique identifier hai; name human-friendly label; status batata hai running, exited, created, restarting etc.

### -d / -i / -t

`-d` detached/background; `-i` stdin open; `-t` pseudo-terminal allocate. `-it` interactive shell ke liye common hai; `-dt` background TTY process ke liye use ho sakta hai.

### exec vs run

`docker exec` existing running container ke andar extra command chalata hai. `docker run` naya container create karta hai.

### attach and detach keys

`docker attach` main process ke streams se attach karta hai. `Ctrl+P`, phir `Ctrl+Q` default detach sequence hai; container ko running chhodta hai.

### exit vs Ctrl+C

Interactive shell se `exit` shell band karta hai; agar wahi main process tha toh container exit ho sakta hai. `Ctrl+C` foreground process ko interrupt signal bhejta hai.

### stop/start/restart/kill

`stop` graceful SIGTERM then timeout ke baad SIGKILL; `start` stopped container start; `restart` restart; `kill` immediate signal (default SIGKILL).

### rm / rm -f / prune

`docker rm` stopped container remove karta hai; `rm -f` running container ko stop karke remove kar sakta hai. `docker container prune` stopped containers clean karta hai.

### rmi and image cleanup

`docker rmi IMAGE` image remove karta hai; referenced/running container use kar raha ho toh conflict aa sakta hai. `docker image prune` dangling images clean karta hai.

### inspect/logs/stats/top

`inspect` low-level JSON details; `logs` stdout/stderr; `stats` live CPU/RAM/network/block I/O; `top` container processes.

## Module flow

```text
Image (docker pull)
       |
       v
docker run
       |
       v
Container created + started
       |
   +---+----------------+
   |                    |
 docker exec         docker logs
   |                    |
   v                    v
Inspect / debug     Observe output
       |
       v
 stop -> rm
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
