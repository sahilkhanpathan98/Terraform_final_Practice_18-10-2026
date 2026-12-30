# Module 7 – Docker Volumes and Storage

**Topics:** 83–95

## Is module ka goal

Is module ke end tak aapko concepts samajh aane chahiye aur lab commands khud run karke verify kar paane chahiye.

## Topic checklist

- [ ] 83 Why Docker volumes are needed
- [ ] 84 Container writable layer
- [ ] 85 Named volumes
- [ ] 86 Anonymous volumes
- [ ] 87 Bind mounts
- [ ] 88 tmpfs mounts
- [ ] 89 docker volume create, ls, inspect
- [ ] 90 Host volume location – /var/lib/docker/volumes/
- [ ] 91 Container path vs host path
- [ ] 92 Container deletion vs volume persistence
- [ ] 93 Volume reattachment to another container
- [ ] 94 Database data persistence
- [ ] 95 Volume backup, restore and cleanup

## Concepts – simple explanation

### Why volumes

Container writable layer is tied to container lifecycle. Volumes keep important data outside that layer.

### Writable layer

Container changes are stored in its writable layer; deleting container removes that layer.

### Named volume

`docker volume create mysql-data`; Docker manages its storage location and lifecycle.

### Anonymous volume

Docker creates a volume without a human-chosen name. It can be harder to track and clean safely.

### Bind mount

Maps a specific host path into container, e.g. `-v $(pwd)/src:/app`. Useful for development and host-managed files.

### tmpfs

Stores data in host memory, not persistent disk; useful for temporary/sensitive runtime data where supported.

### Volume commands

`docker volume create`, `ls`, `inspect` manage and inspect volumes.

### Host location

Local volumes commonly live under `/var/lib/docker/volumes/`, but use `docker volume inspect` rather than assuming path.

### Host vs container path

Left side of bind mount is host path; right side is container path. Named volume syntax is volume-name:container-path.

### Container vs volume deletion

Removing a container does not normally remove a named volume. `docker rm -v` can remove attached anonymous volumes; named volumes are retained.

### Reattach volume

Stop/remove old container and mount same named volume into replacement container at same data path.

### Database persistence

Mount a named volume at the database data directory; verify ownership and backup/restore process.

### Backup/restore/cleanup

Back up volumes before cleanup. `docker volume prune` removes unused volumes and can destroy data that is no longer attached.

## Module flow

```text
Container
   |
   | writes database files
   v
Named Volume (managed outside container layer)
   |
   v
Replacement container can mount same volume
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
