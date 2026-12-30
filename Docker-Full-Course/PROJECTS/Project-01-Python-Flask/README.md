# Project 1 – Python Flask Deployment with Docker

## Goal
Python Flask application ko Docker image mein package karke EC2 par container ke roop mein deploy karna.

## Architecture

```text
Browser
  |
  v
EC2 Host :8080
  |
  | port mapping 8080:5000
  v
Flask Container :5000
  |
  v
Flask Application
```

## Folder structure

```text
Project-01-Python-Flask/
├── app.py
├── requirements.txt
├── Dockerfile
├── .dockerignore
└── README.md
```

## Build and run

```bash
docker build -t flask-demo:v1 .
docker run -d --name flask-demo -p 8080:5000 flask-demo:v1
docker ps
docker logs flask-demo
```

Open `http://EC2-PUBLIC-IP:8080` after allowing TCP 8080 in the EC2 Security Group.

## Cleanup

```bash
docker rm -f flask-demo
```

## Learning checklist
- [ ] Flask listens on `0.0.0.0`
- [ ] Image builds successfully
- [ ] Port mapping works
- [ ] Logs are visible
- [ ] Container runs as non-root
