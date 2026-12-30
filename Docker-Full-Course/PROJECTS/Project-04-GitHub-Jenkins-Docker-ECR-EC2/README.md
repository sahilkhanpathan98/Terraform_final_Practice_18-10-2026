# Project 4 – GitHub + Jenkins + Docker + ECR + EC2

## Goal
GitHub push par Jenkins pipeline trigger ho, Docker image build/test/scan ho, ECR mein push ho, aur EC2 par deploy ho.

## Architecture

```text
Developer
   |
   | git push
   v
GitHub Repository
   |
   | webhook / SCM trigger
   v
Jenkins Pipeline
   |
   +--> Checkout
   +--> Test
   +--> Docker Build
   +--> Vulnerability Scan
   +--> Tag (commit SHA/build number)
   +--> Login to ECR
   +--> Push to ECR
                 |
                 v
              AWS ECR
                 |
                 v
       Deployment EC2 (IAM role)
                 |
                 v
          Pull image + run
                 |
                 v
        Health check / verify
```

## Suggested repository structure

```text
Project-04-GitHub-Jenkins-Docker-ECR-EC2/
├── app/
│   ├── app.py
│   └── requirements.txt
├── Dockerfile
├── .dockerignore
├── Jenkinsfile
└── README.md
```

## Pipeline stages

1. Checkout source from GitHub.
2. Run application tests.
3. Build image with a unique tag (for example Git commit SHA).
4. Scan image; fail pipeline according to agreed vulnerability policy.
5. Authenticate to ECR using Jenkins-managed AWS credentials/role.
6. Push immutable image tag to ECR.
7. Deployment EC2 uses its IAM instance role to authenticate/pull image.
8. Replace container safely and verify health endpoint.
9. If verification fails, deploy previous known-good image tag/digest.

## Security
- Never put AWS access keys or passwords in Jenkinsfile or Git.
- Use Jenkins Credentials or an attached IAM role with least privilege.
- Use separate roles for Jenkins push and EC2 pull where practical.
- Use immutable tags and retain previous deployment version for rollback.
