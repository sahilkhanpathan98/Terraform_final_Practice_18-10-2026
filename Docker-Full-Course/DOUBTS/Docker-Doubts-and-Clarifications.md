# Docker Doubts and Clarifications

## 1. `docker build` vs `docker compose build`

- `docker build -t app:v1 .` ek Dockerfile/build context se ek image build karta hai.
- `docker compose build` Compose file mein defined services ke build configuration ke hisaab se images build karta hai.
- Compose project mein multiple services ho sakti hain, isliye ek command se unki images build ho sakti hain.

```text
Dockerfile + context -> docker build -> one image

compose.yaml -> services with build -> docker compose build
```

## 2. ECR login aur EC2 login alag kyun?

- EC2 par SSH login ka matlab server par shell access milna.
- ECR authentication ka matlab Docker client ko registry se image pull/push karne ki permission milna.
- Dono alag systems hain. EC2 IAM role AWS credentials provide kar sakta hai, lekin Docker ko ECR registry login flow phir bhi chahiye.

```text
SSH -> access to EC2 operating system
IAM role + AWS CLI -> AWS API authorization
ECR docker login -> Docker registry authentication
docker pull -> image download
```

## 3. EC2 par AWS CLI ki zaroorat kyun, agar IAM role laga hai?

IAM role identity/permissions deta hai; AWS CLI AWS API call karne ka client hai. CLI instance role credentials automatically use kar sakta hai. Role CLI ka replacement nahi hai.

## 4. Docker image tag kya hai? Kya tag hum choose karte hain?

Haan, image tag normally developer/team choose karti hai, e.g. `v1`, `v2`, `1.0.0`, build number ya Git commit SHA. Tag image ko identify karne ka readable label hai. Registry policy ke hisaab se tag mutable ya immutable ho sakta hai.

## 5. Image digest mein kya hota hai aur faida kya?

Digest content-addressed cryptographic hash hota hai, e.g. `sha256:...`. Tag move/overwrite ho sakta hai; digest exact image manifest/content ko identify karne ke liye use hota hai. Production deployments mein digest reproducibility aur traceability improve karta hai.

## 6. `chmod +x deploy.sh` ka matlab?

`chmod` file permissions change karta hai. `+x` execute permission add karta hai. Iske baad script ko `./deploy.sh` se execute kiya ja sakta hai, subject to interpreter/shebang and directory permissions.

## 7. `docker rm` vs `docker rmi`

- `docker rm` container remove karta hai.
- `docker rmi` image remove karta hai.
- Agar container image use/refer kar raha hai, image remove karne se pehle container ko remove karna pad sakta hai.

## 8. `docker ps` vs `docker ps -a`

- `docker ps`: only running containers.
- `docker ps -a`: running + stopped/exited + created containers.

## 9. `docker exec` vs `docker run`

- `docker exec`: existing running container ke andar command chalata hai.
- `docker run`: naya container create aur start karta hai.

## 10. `-d`, `-i`, `-t`, `-it`, `-dt`

- `-d`: detached/background.
- `-i`: stdin open.
- `-t`: pseudo terminal allocate.
- `-it`: interactive terminal, commonly shell.
- `-dt`: detached process with TTY; use case ke hisaab se.

## 11. `docker attach` aur Ctrl+P, Ctrl+Q

`attach` container ke main process ke streams se connect karta hai. Default detach key sequence Ctrl+P then Ctrl+Q hai; isse terminal detach hota hai aur container running reh sakta hai. `exit` main process/shell ko stop kar sakta hai.

## 12. `EXPOSE` vs `-p`

`EXPOSE` image metadata/documentation hai; host port open nahi karta. `-p 8080:80` host 8080 ko container 80 se publish karta hai.

## 13. `ENV` vs `ARG`

`ARG` build time par; `ENV` image/container runtime environment mein. Dono ko secrets store karne ka safe vault na samjhein.

## 14. Container mein app `0.0.0.0` par kyun bind kare?

`127.0.0.1` container ke loopback interface tak limited hota hai. Container ke bahar se published port ke through app access karne ke liye app ko usually `0.0.0.0` par listen karna chahiye.

## 15. Port mapping aur AWS Security Group

`-p 8080:80` host EC2 port 8080 ko container port 80 tak forward karta hai. Internet se access ke liye EC2 Security Group/firewall mein host port 8080 allow hona chahiye. App/container ka port aur host port confuse na karein.

## 16. Docker Secrets vs environment variables

Environment variables configuration dene ka convenient tareeka hain, lekin `docker inspect` ya process/debug paths se expose ho sakte hain. Docker Swarm secrets authorized service ko `/run/secrets/...` ke roop mein file mount karte hain. Standalone Docker mein `docker secret` command available nahi; AWS Secrets Manager bhi production option hai.

## 17. Docker healthcheck unhealthy ho toh kya auto-restart hota hai?

Docker healthcheck status ko `healthy`/`unhealthy` mark karta hai. Healthcheck alone container ko restart nahi karta. Restart policy process exit/restart behavior handle karti hai; orchestrator ya external automation unhealthy service par action le sakti hai.

## 18. `docker system prune` safe hai?

Ye unused Docker objects clean karta hai. `docker system prune -a --volumes` zyada destructive ho sakta hai. Volumes mein database data ho sakta hai; pehle `docker system df`, `docker volume ls` aur backup check karein.
