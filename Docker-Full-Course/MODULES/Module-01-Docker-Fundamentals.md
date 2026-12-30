# Module 1 – Docker Fundamentals

**Topics:** 1–11

## Is module ka goal

Is module ke end tak aapko concepts samajh aane chahiye aur lab commands khud run karke verify kar paane chahiye.

## Topic checklist

- [ ] 1 Docker introduction – What is Docker?
- [ ] 2 Why Docker? – Problems Docker solves
- [ ] 3 Traditional deployment vs Docker deployment
- [ ] 4 Virtualization and Hypervisor
- [ ] 5 Virtual Machine vs Docker Container
- [ ] 6 Docker architecture – Client, Daemon, Engine
- [ ] 7 Docker components – Image, Container, Registry
- [ ] 8 Docker Engine, containerd and runc
- [ ] 9 Docker installation – Amazon Linux 2023
- [ ] 10 Docker installation – Ubuntu
- [ ] 11 Docker service – start, stop, enable, status

## Concepts – simple explanation

### Docker kya hai?

Docker application aur uski dependencies ko image mein package karke container ke roop mein run karne ka platform hai. Isse developer aur server ke environment ke beech differences kam hote hain.

### Docker kyun?

Traditional deployment mein library/version mismatch aur machine-to-machine differences se 'mere laptop par chalta hai, server par nahi' wali problem hoti hai. Image repeatable runtime deti hai.

### Traditional vs Docker deployment

Traditional setup mein app, runtime aur libraries server par manually install hote hain. Docker setup mein image mein app aur required dependencies package hoti hain; host Linux kernel share hota hai.

### Virtualization aur Hypervisor

Hypervisor virtual machines create/manage karta hai. Har VM ka apna guest OS hota hai. Docker containers host kernel share karte hain.

### VM vs Container

VM mein guest OS overhead hota hai; container generally lighter hota hai. Container VM ka exact replacement nahi: stronger OS boundary ya different kernel requirement ho toh VM useful hai.

### Docker architecture

CLI/client command bhejta hai Docker daemon ko. Daemon images, containers, networks aur volumes manage karta hai. Docker Engine in components ko provide karta hai.

### Image, Container, Registry

Image = template/package; container = image ka running/created instance; registry = images store/share karne ki jagah, jaise Docker Hub ya ECR.

### Engine, containerd, runc

Docker Engine API/daemon level par management karta hai. containerd container lifecycle manage karta hai; runc OCI runtime ke through container process start karta hai.

### Amazon Linux 2023 install

Typical lab: `sudo dnf update -y`, `sudo dnf install docker -y`, `sudo systemctl enable --now docker`, phir `docker version`. Package availability/version distro repository ke hisaab se verify karein.

### Ubuntu install

Production mein Docker ke official repository instructions follow karein; install ke baad `sudo systemctl enable --now docker` aur `docker version` se verify karein.

### Docker service

`sudo systemctl start docker`, `stop`, `restart`, `enable`, `status` service lifecycle ke liye hain. `enable` boot par start karwata hai; `start` abhi start karta hai.

## Module flow

```text
Developer / Terminal
        |
        v
    Docker CLI
        |
        v
   Docker Daemon
        |
   +----+-----+------+
   |          |      |
 Images   Containers Networks/Volumes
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
