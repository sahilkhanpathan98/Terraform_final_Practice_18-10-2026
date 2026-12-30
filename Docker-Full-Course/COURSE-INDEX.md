# Docker Course Index – 12 Modules / 155 Topics

| Module | Topics | Focus |
|---|---:|---|
| 1. Docker Fundamentals | 1–11 | Docker basics, architecture, installation |
| 2. Commands and Container Lifecycle | 12–30 | Images, containers, lifecycle commands |
| 3. Dockerfile and Image Building | 31–51 | Build images, layers, caching, optimization |
| 4. Application Deployment | 52–60 | Flask, Nginx, ports, PID 1, restart |
| 5. MySQL and Database | 61–70 | MySQL image, initialization, persistence |
| 6. Docker Networking | 71–82 | Bridge, host, DNS, container communication |
| 7. Volumes and Storage | 83–95 | Named volumes, bind mounts, backup |
| 8. Compose and Three-Tier | 96–109 | YAML, services, frontend/backend/database |
| 9. Docker Hub and AWS ECR | 110–123 | Registry, authentication, push/pull, digest |
| 10. Jenkins + Docker CI/CD | 124–133 | Build, tag, push, deploy, rollback |
| 11. Security and Production | 134–144 | Permissions, secrets, scanning, limits, logs |
| 12. Advanced Docker and Projects | 145–155 | Namespaces, cgroups, Swarm, troubleshooting, projects |

## Topic list

### Module 1 – Docker Fundamentals
1. Docker introduction – What is Docker?
2. Why Docker? – Problems Docker solves
3. Traditional deployment vs Docker deployment
4. Virtualization and Hypervisor
5. Virtual Machine vs Docker Container
6. Docker architecture – Client, Daemon, Engine
7. Docker components – Image, Container, Registry
8. Docker Engine, containerd and runc
9. Docker installation – Amazon Linux 2023
10. Docker installation – Ubuntu
11. Docker service – start, stop, enable, status

### Module 2 – Docker Commands and Container Lifecycle
12. docker version and docker info
13. docker pull – Download image
14. docker images – List images
15. docker run – Create and start container
16. docker create vs docker run
17. docker ps vs docker ps -a
18. Container ID, name and status
19. -d – Detached mode
20. -i – Interactive mode
21. -t – TTY / Virtual terminal
22. -it vs -dt
23. docker exec vs docker run
24. docker attach and Ctrl + P, Ctrl + Q
25. exit vs Ctrl + C
26. docker stop, start, restart, kill
27. docker rm and docker rm -f
28. docker container prune
29. docker rmi and image cleanup
30. docker inspect, logs, stats, top

### Module 3 – Dockerfile and Image Building
31. Dockerfile introduction and structure
32. Dockerfile build context
33. FROM – Base image
34. RUN – Build-time command
35. CMD – Default startup command
36. ENTRYPOINT – Main executable
37. CMD vs ENTRYPOINT
38. WORKDIR – Working directory
39. COPY vs ADD
40. EXPOSE – Container port documentation
41. ENV vs ARG
42. USER and LABEL
43. VOLUME instruction
44. Dockerfile custom filename using -f
45. Docker build – docker build -t
46. Docker image layers and caching
47. .dockerignore
48. Image tagging and versioning
49. docker history, save and load
50. Multi-stage Docker builds
51. Image optimization and best practices

### Module 4 – Application Deployment Using Dockerfile
52. Python Flask application deployment
53. requirements.txt and dependencies
54. Dockerfile for Python application
55. Application binding – 0.0.0.0 vs 127.0.0.1
56. Docker port mapping – -p HOST:CONTAINER
57. Nginx container deployment
58. Docker CMD inheritance from base image
59. Container main process – PID 1
60. Container exit reasons and restart policies

### Module 5 – MySQL Dockerfile and Database
61. Official MySQL Docker image
62. MySQL Dockerfile creation
63. MySQL environment variables
64. init.sql and SQL initialization
65. /docker-entrypoint-initdb.d/
66. Database, tables and records creation
67. MySQL container login and SQL commands
68. MySQL port 3306 mapping
69. MySQL database persistence using volumes
70. MySQL initialization troubleshooting

### Module 6 – Docker Networking
71. Docker network architecture
72. Default bridge network
73. Bridge network communication
74. Host networking
75. None networking
76. User-defined bridge network
77. Container-to-container communication
78. Container IP, gateway and subnet
79. Docker DNS and container-name resolution
80. docker network ls, inspect, create
81. connect, disconnect, rm, prune
82. Port mapping and network troubleshooting

### Module 7 – Docker Volumes and Storage
83. Why Docker volumes are needed
84. Container writable layer
85. Named volumes
86. Anonymous volumes
87. Bind mounts
88. tmpfs mounts
89. docker volume create, ls, inspect
90. Host volume location – /var/lib/docker/volumes/
91. Container path vs host path
92. Container deletion vs volume persistence
93. Volume reattachment to another container
94. Database data persistence
95. Volume backup, restore and cleanup

### Module 8 – Docker Compose and 3-Tier Architecture
96. Docker Compose introduction
97. YAML fundamentals and indentation
98. docker-compose.yaml project structure
99. services, build, context, image
100. container_name, ports, environment
101. networks and volumes in Compose
102. depends_on and service startup order
103. Health checks and application readiness
104. docker compose up, down, ps, logs
105. Frontend + Backend + Database architecture
106. AWS RDS connection from backend
107. Environment variables and secret handling
108. Three-tier book management application
109. Compose troubleshooting and service connectivity

### Module 9 – Docker Hub and AWS ECR
110. Docker Registry introduction
111. Docker Hub public and private repositories
112. Docker Hub login
113. Docker Hub image tagging
114. Docker Hub push and pull
115. AWS ECR introduction
116. ECR private repository creation
117. Mutable vs immutable image tags
118. EC2 IAM role and ECR permissions
119. AWS CLI authentication
120. ECR Docker login
121. ECR image build, tag and push
122. ECR image pull and deployment
123. Image versioning and digest

### Module 10 – Jenkins + Docker CI/CD
124. Docker in CI/CD
125. GitHub → Jenkins integration
126. Jenkins Docker build stage
127. Jenkins Docker image tagging
128. Jenkins authentication to ECR
129. Jenkins image push to ECR
130. Deployment EC2 image pull
131. Container deployment automation
132. Jenkinsfile for Docker pipeline
133. Rollback and deployment verification

### Module 11 – Docker Security and Production
134. Docker group and Linux permissions
135. Docker socket security
136. Root vs non-root container
137. Docker secrets and environment variables
138. Image vulnerability scanning
139. Container CPU and memory limits
140. Docker health checks
141. Restart policies
142. Docker logging and log drivers
143. Docker disk usage and cleanup
144. Docker production best practices

### Module 12 – Advanced Docker and Projects
145. Docker namespaces
146. Linux cgroups
147. Container isolation
148. Docker Swarm introduction
149. Docker vs Kubernetes
150. Docker orchestration concepts
151. Docker production troubleshooting
152. Project 1 – Python Flask deployment
153. Project 2 – MySQL + Persistent Volume
154. Project 3 – Frontend + Backend + AWS RDS
155. Project 4 – GitHub + Jenkins + Docker + ECR + EC2
