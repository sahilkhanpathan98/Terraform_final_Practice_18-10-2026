# Jenkins + Terraform + AWS EC2 — Complete Beginner Process Guide

> Goal: GitHub repository mein Terraform code store karna, Jenkins pipeline se Terraform run karna, approval ke baad AWS EC2 provision karna.

---

## 1. Project ka goal

Normally EC2 banane ke liye AWS Console mein manually Launch Instance karte hain. Is lab mein Terraform infrastructure ko code mein define karega aur Jenkins un commands ko automate karega.

**Jenkins infrastructure khud define nahi karta.** Jenkins pipeline Terraform CLI commands chalati hai. Terraform AWS provider/API ke through AWS mein resources create/update karta hai.

## 2. Main tools aur responsibilities

| Tool | Is project mein role |
|---|---|
| VS Code | Code likhne/edit karne ka editor |
| Git | Local changes aur version history manage |
| GitHub | Repository mein code host |
| Jenkins | Pipeline/job automate aur stages execute |
| Terraform | Desired infrastructure define, plan aur provision |
| AWS Provider | Terraform ko AWS APIs se interact karne deta |
| AWS | Actual EC2 infrastructure host karta |
| IAM Role/credentials | Jenkins execution identity ko authorized AWS access dete |
| Terraform State | Terraform ke managed resources ka mapping/record rakhta |

## 3. End-to-end flow diagram

```mermaid
flowchart TD
    A[Developer: VS Code mein Terraform code] --> B[Git add / commit / push]
    B --> C[GitHub Repository]
    C --> D[Jenkins Pipeline Trigger]
    D --> E[Checkout repository]
    E --> F[Execution node par tools/AWS identity check]
    F --> G[terraform init]
    G --> H[terraform fmt -check]
    H --> I[terraform validate]
    I --> J[terraform plan -out=tfplan]
    J --> K{Human approval?}
    K -- Reject --> L[Pipeline stop]
    K -- Approve --> M[terraform apply tfplan]
    M --> N[Terraform AWS API call]
    N --> O[AWS EC2 created/updated]
    O --> P[Terraform state + outputs]
```

## 4. Repository folder structure

```text
Jenkins-Terraform-EC2-Project/
├── Jenkinsfile
├── README.md
├── PROCESS-GUIDE.md
├── .gitignore
└── terraform/
    ├── main.tf
    ├── variables.tf
    ├── outputs.tf
    ├── terraform.tfvars.example
    └── README.md
```

### Files ka purpose

- `Jenkinsfile`: Jenkins ko batata hai kaunse stages aur commands execute karne hain.
- `main.tf`: AWS provider aur EC2 resource ki definition.
- `variables.tf`: Input variables (region, AMI, instance type, tags).
- `outputs.tf`: Apply ke baad instance ID/public IP/DNS output.
- `terraform.tfvars.example`: Sample values; actual `.tfvars` local/private rakho.
- `.gitignore`: State, secrets, local Terraform files ko Git se exclude karta hai.

## 5. Terraform code ka logic

`terraform/main.tf` EC2 resource declare karta hai. Example ke key fields:

```hcl
provider "aws" {
  region = var.aws_region
}

resource "aws_instance" "jenkins_created_ec2" {
  ami           = var.ami_id
  instance_type = var.instance_type

  tags = {
    Name        = var.instance_name
    Provisioned = "Jenkins-Terraform"
    Environment = var.environment
  }
}
```

Yeh desired state hai: selected region mein specified AMI aur instance type ki EC2 resource.

**Region aur AMI ID match honi chahiye.** AMI IDs region-specific hoti hain. Instance type ki regional availability aur cost check karein.

Is starter configuration mein account ke default VPC/networking par reliance ho sakta hai. Default VPC absent ho to subnet/security group explicitly configure karna hoga. Production mein dedicated network/security group choose karein.

## 6. Prerequisites

1. AWS account aur lab ke liye enabled region.
2. Jenkins controller/agent ya execution node.
3. Jenkins execution node par Git, Terraform CLI aur AWS CLI.
4. Jenkins node ke paas AWS IAM role ya secure credentials.
5. EC2 create karne ke liye least-privilege IAM permissions.
6. Region ke liye valid AMI ID.
7. Jenkins pipeline ka Linux agent, agar Jenkinsfile `sh` steps use karta hai.

Verify commands (Jenkins execution node par):

```bash
terraform version
aws --version
aws sts get-caller-identity
```

`aws sts get-caller-identity` se confirm hota hai ki pipeline kis AWS identity se chal rahi hai.

## 7. AWS credentials: Jenkins ko permission kaise milegi?

Preferred approach: Jenkins agent EC2 par ho aur agent instance ko IAM instance profile/role attach ho. Role ko sirf lab ke required actions aur resources ke liye permission do.

Alternative: Jenkins Credentials Store mein securely maintained credentials use karo, suitable credential binding ke through. Secrets ko Jenkinsfile, GitHub, console logs ya `terraform.tfvars` mein commit mat karo.

**Jenkins controller/agent separation:** Terraform commands jis node par run hoti hain, us execution node ko Terraform install aur AWS identity/permissions chahiye. Controller par tools hona enough nahi, agar build separate agent par execute ho raha hai.

## 8. GitHub setup

VS Code terminal mein project root:

```bash
git init
git add .
git commit -m "Add Jenkins Terraform EC2 project"
git branch -M main
git remote add origin https://github.com/ORG/REPO.git
git push -u origin main
```

`ORG/REPO` ko apne GitHub owner/repository se replace karo.

Check before pushing:

```bash
git status
```

Ensure actual `terraform.tfvars`, credentials, `.tfstate`, `.tfplan` Git mein staged nahi hain. `.gitignore` helpful hai, but `git status` se verify zaroor karo.

## 9. Jenkins Pipeline job setup

1. Jenkins dashboard → **New Item**.
2. Job name enter karo.
3. **Pipeline** select → OK.
4. Pipeline configuration mein **Pipeline script from SCM** choose karo.
5. SCM: Git.
6. Repository URL: tumhara GitHub repository URL.
7. Branch: `*/main` (ya configured branch).
8. Script Path: `Jenkinsfile`.
9. Save.
10. Build Now / Build with Parameters run karo.

Private GitHub repo ho to Jenkins credentials configure karo. Public repo ke liye checkout access open ho sakta hai, but credentials policy company ke setup par depend karegi.

## 10. Jenkinsfile stages explained

### Checkout
Jenkins GitHub repository ko workspace mein checkout karta hai.

### Tool/AWS identity check
`terraform version` aur `aws sts get-caller-identity` confirm karte hain ki Terraform installed aur AWS credentials available hain.

### Terraform Init
```bash
terraform init
```
Provider plugins download/initialize karta hai aur configured backend initialize karta hai.

### Format + Validate
```bash
terraform fmt -check
terraform validate
```
Formatting aur configuration syntax/structure verify karte hain. Ye AWS infrastructure create nahi karte.

### Plan
```bash
terraform plan -out=tfplan
```
Terraform desired config, current state aur provider refresh information ke basis par proposed changes calculate karta hai. Saved plan approval ke liye artifact hota hai.

### Approval
Jenkins `input` stage authorized reviewer ko pause/approve ka opportunity deti hai. Production mein approval permissions restricted honi chahiye.

### Apply
```bash
terraform apply tfplan
```
Saved plan ke changes execute karta hai. AWS APIs ke through EC2 provision/update hota hai.

## 11. Jenkinsfile ke simplified flow ka pseudocode

```groovy
pipeline {
  agent any
  stages {
    stage('Checkout') { /* GitHub code fetch */ }
    stage('Init') { /* terraform init */ }
    stage('Validate') { /* fmt + validate */ }
    stage('Plan') { /* terraform plan */ }
    stage('Approval') { /* human approval */ }
    stage('Apply') { /* terraform apply saved plan */ }
  }
}
```

Project ZIP mein full Jenkinsfile diya gaya hai. `sh` Linux/Unix agents ke liye hai; Windows agent par `bat` ya PowerShell steps aur appropriate Terraform/AWS setup use karo.

## 12. State management

Terraform state Terraform ko batata hai ki configuration se managed real resources ka mapping kya hai.

- Local state Jenkins workspace mein ephemeral ho sakti hai; workspace clean/recreated hone par state lost ho sakti hai.
- Team/production workflows mein remote backend (commonly S3) configure karein, access tightly restrict karein, encryption enable karein, aur supported state-locking mechanism configure karein.
- State files sensitive information contain kar sakti hain.
- State files GitHub par commit na karein.
- Shared backend ke saath concurrent runs ko safely control karein.

**Starter ZIP ka simple example remote backend automatically configure nahi karta.** Multi-run/team usage se pehle backend design karna zaroori hai.

## 13. Common errors

| Error | Likely reason | Check |
|---|---|---|
| `terraform: command not found` | Terraform absent/PATH issue on execution node | `terraform version` |
| AWS credential error | Role/credentials unavailable | `aws sts get-caller-identity` |
| `InvalidAMIID.NotFound` | Wrong region/AMI | AMI selected region mein verify |
| Default VPC/subnet missing | Network assumptions incorrect | Explicit subnet + security group configure |
| Jenkins `sh` fails | Windows agent or no shell | Linux agent or `bat`/PowerShell |
| `AccessDenied` | IAM permissions insufficient | IAM role policy and resource scope |
| Concurrent state operation | Lock contention | Check backend lock; don't force-unlock blindly |
| Apply plan outdated | State/config changed after plan | Generate fresh plan and review again |

## 14. Cleanup

Resources create karne ke baad lab end par cost avoid karne ke liye cleanup plan banao.

- Terraform ke same state/backend/workspace se destroy plan review karo.
- Sirf lab ke resources destroy karo.
- Shared/default VPC, shared security groups, or unrelated resources ko destroy mat karo.
- Jenkins workspace aur state ko cleanup karne se pehle state/backend preservation confirm karo.

Example manual cleanup (only after careful review):

```bash
cd terraform
terraform plan -destroy
terraform destroy
```

Do not add an unprotected automatic `destroy` stage to this provisioning pipeline.

## 15. Production safety checklist

- [ ] IAM least privilege
- [ ] No AWS keys in repository/Jenkinsfile
- [ ] Protected branch and review
- [ ] Protected approval stage
- [ ] Remote state with access control/encryption/locking
- [ ] Plan artifact reviewed and apply uses the reviewed plan
- [ ] No unrestricted public inbound rules
- [ ] Cost/region/AMI checked
- [ ] Cleanup ownership and process documented
- [ ] Jenkins agents/workspaces appropriately isolated

## 16. Interview summary

Jenkins automates the Terraform workflow. Code is committed to GitHub, Jenkins checks it out, runs init/format/validate/plan, pauses for approval, and applies the reviewed plan. Terraform uses the AWS provider and authorized IAM identity to provision infrastructure. State records the managed-resource mapping and should be stored securely in a remote backend for team/production workflows.
