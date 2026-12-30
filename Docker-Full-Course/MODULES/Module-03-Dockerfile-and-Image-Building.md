# Module 3 – Dockerfile and Image Building

**Topics:** 31–51

## Is module ka goal

Is module ke end tak aapko concepts samajh aane chahiye aur lab commands khud run karke verify kar paane chahiye.

## Topic checklist

- [ ] 31 Dockerfile introduction and structure
- [ ] 32 Dockerfile build context
- [ ] 33 FROM – Base image
- [ ] 34 RUN – Build-time command
- [ ] 35 CMD – Default startup command
- [ ] 36 ENTRYPOINT – Main executable
- [ ] 37 CMD vs ENTRYPOINT
- [ ] 38 WORKDIR – Working directory
- [ ] 39 COPY vs ADD
- [ ] 40 EXPOSE – Container port documentation
- [ ] 41 ENV vs ARG
- [ ] 42 USER and LABEL
- [ ] 43 VOLUME instruction
- [ ] 44 Dockerfile custom filename using -f
- [ ] 45 Docker build – docker build -t
- [ ] 46 Docker image layers and caching
- [ ] 47 .dockerignore
- [ ] 48 Image tagging and versioning
- [ ] 49 docker history, save and load
- [ ] 50 Multi-stage Docker builds
- [ ] 51 Image optimization and best practices

## Concepts – simple explanation

### Dockerfile

Text file containing instructions to build an image. It is a recipe, not a running container.

### Build context

Directory/files Docker CLI sends to builder. `COPY` source paths are relative to build context, not necessarily Dockerfile directory.

### FROM

Base image select karta hai, e.g. `FROM python:3.12-slim`. Pin a trusted version/digest for repeatability.

### RUN

Image build ke waqt command execute karta hai, e.g. install packages. RUN ka result image layer mein save hota hai.

### CMD

Container start par default command/arguments. User command override kar sakta hai.

### ENTRYPOINT

Container ka primary executable define karta hai. CMD often default arguments provide karta hai.

### CMD vs ENTRYPOINT

ENTRYPOINT executable ko fix karta hai; CMD default command/args deta hai. Exec form preferred: `CMD ["python", "app.py"]`.

### WORKDIR

Subsequent RUN/COPY/CMD ke liye working directory set karta hai; directory absent ho toh create hoti hai.

### COPY vs ADD

COPY simple local files copy karta hai. ADD extra archive/URL behaviors rakhta hai; ordinary copy ke liye COPY prefer karein.

### EXPOSE

Image metadata/documentation mein container port batata hai; host port publish nahi karta. Publish ke liye `-p` use hota hai.

### ENV vs ARG

ARG build-time variable; ENV image/container environment mein available ho sakta hai. Secret ko ARG/ENV mein bake na karein.

### USER and LABEL

USER runtime/build command ke user ko set karta hai. LABEL image metadata add karta hai.

### VOLUME

Image mein mount point declare karta hai; actual persistent storage runtime volume/bind mount se attach karein.

### Custom Dockerfile

`docker build -f Dockerfile.dev -t app:dev .`; `-f` file choose karta hai, final `.` build context hai.

### Build and tag

`docker build -t sahil-backend:v1 .`; `-t` image name:tag set karta hai.

### Layers and cache

Most Dockerfile instructions create/cache layers. Stable dependency files pehle COPY karne se code change par dependency layer cache ho sakti hai.

### .dockerignore

Build context se unnecessary files (e.g. `.git`, `.env`, `node_modules`) exclude karta hai. Secrets ko context mein bhejne se bachata hai.

### Tagging/versioning

Tags human-readable labels hain, e.g. `v1`, `1.4.2`, commit SHA. `latest` automatic newest guarantee nahi karta.

### history/save/load

`docker history` layers/build history; `docker save` image archive export; `docker load` archive se image import.

### Multi-stage build

Builder stage mein compile/build tools; final stage mein sirf runtime artifact copy. Final image chhoti aur attack surface kam ho sakti hai.

### Optimization

Small trusted base, pinned versions, multi-stage, `.dockerignore`, fewer layers where practical, non-root runtime, vulnerability scan.

## Module flow

```text
Dockerfile + Build Context
          |
          v
     docker build
          |
          v
     Image Layers
          |
          v
    Tagged Image
          |
          v
   Registry / Container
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
