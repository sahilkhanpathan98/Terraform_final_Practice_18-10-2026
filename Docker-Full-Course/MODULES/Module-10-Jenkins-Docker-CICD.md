# Module 10 – Jenkins + Docker CI/CD

**Topics:** 124–133

## Is module ka goal

Is module ke end tak aapko concepts samajh aane chahiye aur lab commands khud run karke verify kar paane chahiye.

## Topic checklist

- [ ] 124 Docker in CI/CD
- [ ] 125 GitHub → Jenkins integration
- [ ] 126 Jenkins Docker build stage
- [ ] 127 Jenkins Docker image tagging
- [ ] 128 Jenkins authentication to ECR
- [ ] 129 Jenkins image push to ECR
- [ ] 130 Deployment EC2 image pull
- [ ] 131 Container deployment automation
- [ ] 132 Jenkinsfile for Docker pipeline
- [ ] 133 Rollback and deployment verification

## Concepts – simple explanation

### Docker in CI/CD

Pipeline automatically builds, tests, scans, tags and publishes image after source change.

### GitHub → Jenkins

Webhook or SCM polling triggers pipeline when repository changes. Jenkins needs repository access and correct Jenkinsfile path.

### Build stage

Jenkins checks out source and runs `docker build` from correct build context.

### Tagging

Use immutable build tag such as Git commit SHA or build number; avoid relying only on latest.

### ECR auth

Jenkins agent needs AWS credentials/role with least-privilege ECR permissions. Authenticate using ECR login flow.

### Push

After successful build/test/scan, tag and push image to ECR.

### Deployment pull

Deployment EC2 gets access via IAM instance role and pulls the approved image.

### Automation

Pipeline can SSH/SSM to deployment host or use a deployment agent. Avoid exposing SSH keys in repository.

### Jenkinsfile

Pipeline-as-code file defines checkout, build, test, scan, login, push and deploy stages.

### Rollback/verification

Keep prior immutable image tag/digest; deploy known-good version on failure. Verify container health, logs and HTTP response.

## Module flow

```text
GitHub Push
    |
    v
 Jenkins Trigger
    |
    v
 Checkout -> Test -> Docker Build -> Scan
                               |
                               v
                         Tag + Push ECR
                               |
                               v
                         Deploy on EC2
                               |
                               v
                         Verify / Rollback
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
