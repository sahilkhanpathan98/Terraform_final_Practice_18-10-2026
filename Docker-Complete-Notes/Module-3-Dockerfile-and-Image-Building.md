# Module 3 – Dockerfile and Image Building

## 1. Dockerfile kya hai?

Dockerfile ek text file hai jisme instructions hoti hain. Docker in instructions ko follow karke image build karta hai.

```mermaid
flowchart TD
    A["Application Code + Dockerfile"] --> B["docker build"]
    B --> C["Docker Image"]
    C --> D["docker run"]
    D --> E["Running Container"]
```

## 2. Basic Dockerfile example

```dockerfile
FROM python:3.12-slim

WORKDIR /app

COPY requirements.txt .

RUN pip install --no-cache-dir -r requirements.txt

COPY . .

EXPOSE 5000

CMD ["python", "app.py"]
```

## 3. Dockerfile instructions

### `FROM`

Base image select karta hai.

```dockerfile
FROM ubuntu:22.04
```

### `WORKDIR`

Container image ke andar working directory set karta hai. Directory nahi ho toh create bhi ho sakti hai.

```dockerfile
WORKDIR /app
```

### `COPY`

Build context se local file/folder image mein copy karta hai.

```dockerfile
COPY app.py /app/
COPY requirements.txt .
```

### `ADD`

`COPY` jaisa local copy kar sakta hai, plus local tar archive auto-extract kar sakta hai. URL support bhi hai, lekin normal file copy ke liye `COPY` prefer karo.

```dockerfile
ADD files.tar.gz /app/
```

### `RUN`

Image build ke time command execute karta hai.

```dockerfile
RUN apt-get update && apt-get install -y nginx
```

### `EXPOSE`

Image metadata mein batata hai ki application kaunsa port use karne ka intention rakhti hai. Ye khud host port publish nahi karta.

```dockerfile
EXPOSE 80
```

Actual publishing runtime par:

```bash
docker run -d -p 8080:80 nginx
```

### `CMD`

Container start hone par default command/arguments provide karta hai. Runtime par command override ho sakti hai.

```dockerfile
CMD ["python", "app.py"]
```

### `ENTRYPOINT`

Container ka primary executable define karta hai.

```dockerfile
ENTRYPOINT ["python"]
CMD ["app.py"]
```

Combined default command: `python app.py`.

### CMD vs ENTRYPOINT

| CMD | ENTRYPOINT |
|---|---|
| Default command/arguments deta hai | Main executable define karta hai |
| Runtime command se easily replace ho sakta hai | Runtime arguments usually executable ke arguments bante hain |
| Default arguments ke liye useful | Fixed application executable ke liye useful |

### `ARG`

Build-time variable. `--build-arg` se value pass kar sakte hain.

```dockerfile
ARG APP_VERSION=1.0
RUN echo "Building version $APP_VERSION"
```

Build:

```bash
docker build --build-arg APP_VERSION=2.0 -t myapp .
```

### `ENV`

Image configuration mein environment variable set karta hai. Build ke later instructions aur container runtime dono mein available ho sakta hai.

```dockerfile
ENV APP_ENV=production
```

Runtime override:

```bash
docker run -e APP_ENV=development myapp
```

### ARG vs ENV

| ARG | ENV |
|---|---|
| Build argument | Environment variable |
| `--build-arg` se pass hota hai | `-e` se runtime override ho sakta hai |
| Automatically runtime env variable nahi banta | Image config mein persist hota hai |

Secrets ko ARG/ENV ya Dockerfile mein hardcode mat karo.

### `USER`

Subsequent Dockerfile instructions aur default container process kis Linux user se execute honge, ye set karta hai.

```dockerfile
FROM ubuntu:22.04
RUN useradd -m appuser
USER appuser
CMD ["whoami"]
```

Application ko non-root user se run karna better security practice hai.

### `LABEL`

Image ke saath metadata attach karta hai.

```dockerfile
LABEL app="mywebsite"
LABEL version="1.0"
```

Inspect:

```bash
docker inspect --format='{{json .Config.Labels}}' myimage
```

### `VOLUME`

Container ke andar ek mount point declare karta hai.

```dockerfile
VOLUME ["/data"]
```

Simple meaning: Docker ko batana ki container ka `/data` folder volume storage se connect hone ke liye hai. Runtime par Docker anonymous volume create/mount kar sakta hai, agar alag volume specify na ho.

Named volume explicitly attach karna:

```bash
docker run -d --name app1 -v mydata:/data ubuntu sleep 3600
```

Ab `/data` mein file likhne par data `mydata` volume mein store hota hai.

```bash
docker exec app1 sh -c 'echo Hello Docker > /data/test.txt'
docker exec app1 cat /data/test.txt
docker volume ls
```

Container remove hone par named volume normally alag se rehta hai, jab tak tum use explicitly remove na karo.

### Volume mount ka flow

```mermaid
flowchart TD
    C["Container path: /data"] <-->|"Volume mount"| V["Named Docker Volume: mydata"]
    V --> H["Docker host storage"]
    W["Application writes file"] --> C
```

Docker volume data host par Docker-managed storage mein hota hai. Linux par commonly `/var/lib/docker/volumes/` ke andar, lekin exact location installation/configuration ke hisaab se vary kar sakti hai.

**Mount ka matlab:** Storage ko folder ke saath connect karna. Ye normal `cp` command nahi hai; connected storage par write hota hai.

### `-v` vs Dockerfile `VOLUME`

- `VOLUME ["/data"]` = Dockerfile mein mount point declare karta hai.
- `-v mydata:/data` = Runtime par named volume `mydata` ko `/data` se connect karta hai.

## 4. Custom Dockerfile filename using `-f`

Default filename `Dockerfile` hota hai. Custom filename select karne ke liye `-f` use hota hai.

```bash
docker build -f Dockerfile.dev -t myapp-dev .
docker build -f Dockerfile.prod -t myapp-prod .
```

- `-f` = Dockerfile select karo.
- `-t` = Image name/tag do.
- `.` = Build context current directory.

## 5. Build image with `docker build -t`

```bash
docker build -t myapp:v1 .
```

| Part | Meaning |
|---|---|
| `docker build` | Image build karo |
| `-t` | Image name/tag set karo |
| `myapp` | Image name |
| `v1` | Tag/version |
| `.` | Current directory build context |

## 6. Image layers

Docker image multiple filesystem layers se milkar banti hai. Dockerfile ki kuch instructions image layers create karti hain.

```dockerfile
FROM ubuntu:22.04
RUN apt-get update
RUN apt-get install -y nginx
COPY index.html /var/www/html/
CMD ["nginx", "-g", "daemon off;"]
```

```mermaid
flowchart BT
    L1["Base layer: Ubuntu"] --> L2["Package update layer"]
    L2 --> L3["NGINX install layer"]
    L3 --> L4["Application file layer"]
    L4 --> IMG["Final Image"]
```

`CMD` jaise metadata/config instructions ka behavior filesystem-changing `RUN`/`COPY` se alag hota hai; har instruction ko same type ki filesystem layer mat samjho.

## 7. Layer caching

Docker build ke waqt previous build ki reusable layers cache se use kar sakta hai, agar instruction aur uske relevant inputs unchanged hon.

Agar sirf `index.html` change hua, toh pehle ke unchanged steps cache se reuse ho sakte hain. Changed step aur uske baad ke dependent steps rebuild ho sakte hain.

```mermaid
flowchart TD
    A["FROM ubuntu"] --> B["RUN apt-get update"]
    B --> C["RUN install nginx"]
    C --> D["COPY index.html"]
    A --> A1["Unchanged: cache reuse"]
    B --> B1["Unchanged: cache reuse"]
    C --> C1["Unchanged: cache reuse"]
    D --> D1["File changed: rebuild"]
```

## 8. `.dockerignore`

Build context se unnecessary files exclude karta hai.

Example `.dockerignore`:

```text
.git
node_modules
*.log
__pycache__
.env
```

Isse build context chhota ho sakta hai. `.dockerignore` secret management ka replacement nahi hai; secrets ko build context/image mein bhejne se hi bacho.

## 9. Image tagging and versioning

Build with version:

```bash
docker build -t myapp:v1 .
docker build -t myapp:v2 .
docker images
```

Existing image ko extra tag:

```bash
docker tag myapp:v1 myapp:latest
```

`latest` automatically newest image nahi hota. Ye sirf ek tag hai jise explicitly assign kiya jata hai.

## 10. `docker history`

Image ke build history/layers aur commands ka overview:

```bash
docker history myapp:v1
```

## 11. `docker save` and `docker load`

Image ko TAR archive mein save:

```bash
docker save -o myapp.tar myapp:v1
```

Archive ko doosre Docker host par copy karo, phir import:

```bash
docker load -i myapp.tar
```

```mermaid
flowchart TD
    A["Host 1: myapp:v1 image"] --> B["docker save"]
    B --> C["myapp.tar archive"]
    C --> D["Copy archive to Host 2"]
    D --> E["docker load"]
    E --> F["Host 2: myapp:v1 image"]
```

`docker save/load` images ke liye hai. Container ke changed writable-layer data ka backup karne ka same command nahi hai.

## 12. Multi-stage Docker builds

Build tools aur final runtime ko alag stages mein rakhna.

Example Java application:

```dockerfile
# Stage 1: Build
FROM maven:3.9-eclipse-temurin-17 AS build
WORKDIR /app
COPY . .
RUN mvn clean package

# Stage 2: Runtime
FROM eclipse-temurin:17-jre
WORKDIR /app
COPY --from=build /app/target/*.jar app.jar
CMD ["java", "-jar", "app.jar"]
```

```mermaid
flowchart TD
    S1["Stage 1: Maven + JDK + Source Code"] --> BUILD["Build application"]
    BUILD --> JAR["app.jar"]
    JAR -->|"COPY --from=build"| S2["Stage 2: Java Runtime"]
    S2 --> FINAL["Final image with app.jar"]
```

`COPY --from=build` first stage se required build output second stage mein copy karta hai. Maven aur source code ko final image mein rakhna zaroori nahi.

## 13. Image optimization best practices

1. Requirement ke hisaab se small base image choose karo.
2. Multi-stage build use karo.
3. `.dockerignore` se unnecessary files exclude karo.
4. Package install aur cleanup carefully karo.
5. Non-root user se application run karo.
6. Secrets ko image mein bake mat karo.
7. Explicit version tags use karo.
8. Unnecessary packages aur files final image mein mat rakho.

Example:

```dockerfile
FROM python:3.12-slim

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

RUN useradd --create-home appuser
USER appuser

CMD ["python", "app.py"]
```

## 14. Module 3 Quick Revision

| Feature / Command | Purpose |
|---|---|
| `FROM` | Base image |
| `WORKDIR` | Working folder |
| `COPY` / `ADD` | Files add karna |
| `RUN` | Build-time command |
| `EXPOSE` | Intended container port metadata |
| `CMD` / `ENTRYPOINT` | Container start behavior |
| `ARG` / `ENV` | Variables |
| `USER` | Execution user |
| `LABEL` | Image metadata |
| `VOLUME` | Mount point declare |
| `docker build -t` | Image build + tag |
| `-f` | Custom Dockerfile select |
| Layers/cache | Build reuse |
| `.dockerignore` | Build context se files exclude |
| `docker tag` | Existing image ko another tag |
| `docker history` | Image history |
| `docker save/load` | Image archive export/import |
| Multi-stage build | Build/runtime stages separate |
| Optimization | Smaller, safer, efficient image |
