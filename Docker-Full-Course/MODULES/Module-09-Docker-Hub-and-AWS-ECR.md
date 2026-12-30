# Module 9 – Docker Hub and AWS ECR

**Topics:** 110–123

## Is module ka goal

Is module ke end tak aapko concepts samajh aane chahiye aur lab commands khud run karke verify kar paane chahiye.

## Topic checklist

- [ ] 110 Docker Registry introduction
- [ ] 111 Docker Hub public and private repositories
- [ ] 112 Docker Hub login
- [ ] 113 Docker Hub image tagging
- [ ] 114 Docker Hub push and pull
- [ ] 115 AWS ECR introduction
- [ ] 116 ECR private repository creation
- [ ] 117 Mutable vs immutable image tags
- [ ] 118 EC2 IAM role and ECR permissions
- [ ] 119 AWS CLI authentication
- [ ] 120 ECR Docker login
- [ ] 121 ECR image build, tag and push
- [ ] 122 ECR image pull and deployment
- [ ] 123 Image versioning and digest

## Concepts – simple explanation

### Registry

Registry stores Docker/OCI images so build systems and servers can push/pull them.

### Docker Hub

Public repositories can be pulled by anyone; private repositories require authorization.

### Docker Hub login

`docker login` authenticates the Docker client. Prefer access token over account password where supported.

### Tagging

`docker tag local:tag USER/REPO:tag` adds another reference to the same image.

### Push/pull

`docker push USER/REPO:v1` uploads; `docker pull USER/REPO:v1` downloads.

### ECR

Amazon Elastic Container Registry is AWS managed image registry; private repositories are commonly used for company images.

### Repository

Create an ECR repository in the same AWS account/region used by build/deploy workflow.

### Mutable vs immutable

Mutable tags can be overwritten; immutable tags prevent overwriting an existing tag. Immutable version tags improve traceability.

### EC2 IAM role

Attach least-privilege IAM role to EC2. It can authorize ECR actions without storing long-lived AWS keys on server.

### AWS CLI

CLI is a client to call AWS APIs. On EC2, it can use instance role credentials automatically; IAM role does not remove need for an API client/registry login flow.

### ECR login

`aws ecr get-login-password --region REGION | docker login --username AWS --password-stdin ACCOUNT.dkr.ecr.REGION.amazonaws.com`.

### Build/tag/push

Build local image, tag it with full ECR URI, then push.

### Pull/deploy

Deployment host authenticates to ECR, pulls exact tag/digest, then runs/replaces container.

### Digest

Digest is content-addressed hash of image manifest; tags are labels and may move, digest identifies exact content.

## Module flow

```text
Developer / Jenkins
      |
      v
 docker build
      |
      v
 tag ECR URI
      |
      v
  docker push
      |
      v
     ECR
      |
      v
 EC2 docker pull
      |
      v
 Run container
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
