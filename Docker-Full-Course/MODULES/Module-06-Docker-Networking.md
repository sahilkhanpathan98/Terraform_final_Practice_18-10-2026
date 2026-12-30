# Module 6 – Docker Networking

**Topics:** 71–82

## Is module ka goal

Is module ke end tak aapko concepts samajh aane chahiye aur lab commands khud run karke verify kar paane chahiye.

## Topic checklist

- [ ] 71 Docker network architecture
- [ ] 72 Default bridge network
- [ ] 73 Bridge network communication
- [ ] 74 Host networking
- [ ] 75 None networking
- [ ] 76 User-defined bridge network
- [ ] 77 Container-to-container communication
- [ ] 78 Container IP, gateway and subnet
- [ ] 79 Docker DNS and container-name resolution
- [ ] 80 docker network ls, inspect, create
- [ ] 81 connect, disconnect, rm, prune
- [ ] 82 Port mapping and network troubleshooting

## Concepts – simple explanation

### Network architecture

Docker networks connect containers and control connectivity to host/external networks.

### Default bridge

Default bridge is created automatically. Containers can communicate using IP; user-defined bridge is generally preferred for automatic DNS by container name.

### Bridge communication

Containers attached to same bridge network can communicate through that network, subject to app listening and firewall rules.

### Host networking

Container shares host network namespace; port publishing is generally not used. Isolation is reduced and behavior is platform-dependent.

### None networking

Container gets no normal external network interface (loopback remains). Useful for isolated tasks.

### User-defined bridge

`docker network create app-net`; attach containers to same network for isolation and name-based discovery.

### Container communication

Example: backend connects to database using service/container DNS name and internal DB port, not host-published port.

### IP/gateway/subnet

`docker network inspect app-net` shows subnet, gateway and connected endpoints. Container IPs can change; use names where possible.

### Docker DNS

On user-defined networks, Docker provides embedded DNS so containers can resolve each other by name/alias.

### Network commands

`docker network ls`, `inspect`, `create` list, inspect and create networks.

### connect/disconnect/rm/prune

`docker network connect app-net container`; disconnect removes endpoint; `rm` removes unused network; `prune` cleans unused networks.

### Troubleshooting

Check same network, DNS name, target port, app bind address, container logs, host firewall and cloud Security Group.

## Module flow

```text
Frontend Container
       |
       | app-net (user-defined bridge)
       v
Backend Container
       |
       | app-net
       v
Database Container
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
