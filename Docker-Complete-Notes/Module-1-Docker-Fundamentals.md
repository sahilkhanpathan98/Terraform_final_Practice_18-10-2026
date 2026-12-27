# Module 1 – Docker Fundamentals

## 1. Docker kya hai?

Docker ek platform hai jisse application aur uski required dependencies ko ek package (Docker Image) mein pack karke run kar sakte hain.

Simple example: Application ko ek box mein pack kar do. Us box ko compatible Docker environment par run kar sakte ho.

### Docker ki zarurat kyun?

Alag-alag servers par Java/Python versions, libraries aur configurations alag ho sakte hain. Is wajah se application ek machine par chalti hai aur doosri par fail ho sakti hai.

Docker application aur uska environment image mein package karta hai.

```mermaid
flowchart TD
    A["Application Code"] --> B["Required Libraries"]
    B --> C["Docker Image"]
    C --> D["Docker Container"]
    D --> E["Application Running"]
```

## 2. Virtual Machine vs Container

| Virtual Machine | Container |
|---|---|
| Apna full Guest OS hota hai | Host OS kernel share karta hai |
| Usually heavier | Usually lightweight |
| Hypervisor use hota hai | Container runtime use hota hai |
| Boot comparatively slow | Start generally fast |

```mermaid
flowchart TB
    subgraph VM["Virtual Machine Model"]
      H1["Physical Server"] --> HV["Hypervisor"]
      HV --> VM1["VM 1: Guest OS + App"]
      HV --> VM2["VM 2: Guest OS + App"]
    end
    subgraph CT["Container Model"]
      H2["Physical Server"] --> OS["Host OS Kernel"]
      OS --> D["Docker Engine"]
      D --> C1["Container 1: App + Libraries"]
      D --> C2["Container 2: App + Libraries"]
    end
```

**Yaad rakho:** Container lightweight hota hai kyunki har container ke andar separate full operating system nahi hota.

## 3. Docker Image vs Container

- **Image:** Application ka packaged template/blueprint.
- **Container:** Image ka running instance.

Ek image se multiple containers create ho sakte hain.

```mermaid
flowchart TD
    I["Docker Image: nginx"] --> C1["Container 1"]
    I --> C2["Container 2"]
    I --> C3["Container 3"]
```

## 4. Docker Architecture

Main components:

- **Docker Client:** User ka command interface, jaise `docker run`.
- **Docker Daemon (`dockerd`):** Docker objects manage karta hai.
- **containerd:** Container lifecycle manage karne mein help karta hai.
- **runc:** OCI runtime jo container ko start karta hai.
- **Image:** Container banane ka template.
- **Registry:** Images store/share karne ki jagah, e.g. Docker Hub.

```mermaid
flowchart TD
    U["User: docker run nginx"] --> CLI["Docker Client"]
    CLI --> SOCK["Docker API / Socket"]
    SOCK --> D["Docker Daemon: dockerd"]
    D --> CD["containerd"]
    CD --> R["runc"]
    R --> C["Running Container"]
    D <--> REG["Image Registry"]
```

### Important Linux paths / binaries

| Path | Purpose |
|---|---|
| `/usr/bin/docker` | Docker CLI client |
| `/usr/bin/dockerd` | Docker daemon binary (path may vary) |
| `/var/run/docker.sock` | Local Docker API socket |
| `/var/lib/docker/` | Docker data directory on many installations |

Exact paths installation aur configuration ke hisaab se vary kar sakte hain.

## 5. Docker Registry kya hai?

Registry ek place hai jahan Docker images store hoti hain.

```mermaid
flowchart LR
    R["Docker Registry"] -->|"docker pull"| H["Your Docker Host"]
    H -->|"docker run"| C["Container"]
    H -->|"docker push"| R
```

- `docker pull` = Registry se image download.
- `docker push` = Image registry par upload.

## 6. EC2 par Docker practice

Practice environment mein Amazon Linux 2023 EC2 instance use kiya gaya.

```bash
docker --version
docker info
sudo systemctl status docker
```

Service start/enable karne ke common commands:

```bash
sudo systemctl start docker
sudo systemctl enable docker
```

`docker info` Docker client/server aur configuration ki details dikhata hai.

## 7. Module 1 Revision

- Docker application ko package aur run karne mein help karta hai.
- Image = template; Container = image ka instance.
- Client command bhejta hai; daemon Docker objects manage karta hai.
- Registry images store karti hai.
- Container host kernel share karta hai.
