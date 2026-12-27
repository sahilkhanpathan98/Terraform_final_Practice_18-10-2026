# Docker Complete Notes (Hinglish)

Beginner-friendly Docker learning notes in simple Hinglish with practical commands, examples, and GitHub Mermaid diagrams.

## Course Index

| Module | Coverage |
|---|---|
| [Module 1 – Docker Fundamentals](Module-1-Docker-Fundamentals.md) | Docker introduction, VM vs Container, Image vs Container, architecture, registry, EC2 setup |
| [Module 2 – Docker Commands and Container Lifecycle](Module-2-Docker-Commands-and-Container-Lifecycle.md) | Docker commands, run modes, exec/attach, logs, inspect, stats, lifecycle, networking and port mapping |
| [Module 3 – Dockerfile and Image Building](Module-3-Dockerfile-and-Image-Building.md) | Dockerfile instructions, volumes, build, layers, cache, .dockerignore, tagging, save/load, multi-stage builds, optimization |

## Overall Learning Flow

```mermaid
flowchart TD
    A["Module 1: Docker Fundamentals"] --> B["Understand Docker and Architecture"]
    B --> C["Module 2: Commands & Container Lifecycle"]
    C --> D["Run and Manage Containers"]
    D --> E["Networking & Port Mapping"]
    E --> F["Module 3: Dockerfile & Image Building"]
    F --> G["Build Custom Images"]
    G --> H["Layers, Cache & Optimization"]
```

## Practice Environment

- AWS EC2
- Amazon Linux 2023
- Docker 25.x practice environment
- NGINX container
- Example port mapping: host `8080` → container `80`

> Examples are for learning. Verify your own Docker version, OS, ports, and AWS Security Group before running commands.

## GitHub

All diagrams use Mermaid syntax, which GitHub can render in Markdown files.
