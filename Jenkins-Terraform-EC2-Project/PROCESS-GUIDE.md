# Process Guide — Jenkins + Terraform

## End-to-end flow

```mermaid
flowchart TD
    A[Developer pushes project to GitHub] --> B[Jenkins Pipeline starts]
    B --> C[Checkout SCM]
    C --> D[Check Git / Terraform / AWS CLI]
    D --> E[AWS STS identity check]
    E --> F[terraform init]
    F --> G[terraform fmt -check]
    G --> H[terraform validate]
    H --> I[terraform plan -out=tfplan]
    I --> J{Manual approval}
    J -- Reject / Abort --> K[Pipeline stops]
    J -- Approve --> L[terraform apply tfplan]
    L --> M[EC2 created or updated in AWS]
```

## Where each file is used

| File | Purpose |
|---|---|
| `Jenkinsfile` | Defines Jenkins stages and commands |
| `terraform/main.tf` | AWS provider and EC2 resource |
| `terraform/variables.tf` | Declares input variables |
| `terraform/terraform.tfvars` | Supplies practice values |
| `terraform/versions.tf` | Terraform/provider version constraints |
| `terraform/.gitignore` | Prevents local state/cache/plans from being committed |
| `.gitignore` | Repository-level exclusions |

## Jenkins job configuration

1. Create a Pipeline job.
2. Under Pipeline, select **Pipeline script from SCM**.
3. SCM: Git.
4. Repository URL: your GitHub repository URL.
5. Branch: the branch containing this project (for example `*/main` or `*/master`).
6. Script Path: `Jenkins-Terraform-EC2-Project/Jenkinsfile` if repository root is above this project folder; otherwise `Jenkinsfile`.
7. Save and run **Build Now**.

## Credentials and AWS access

Attach an IAM role/instance profile to the Jenkins EC2 instance. Grant only the AWS actions and resources needed for this lab. The pipeline calls `aws sts get-caller-identity`; Terraform AWS provider also uses the instance role credentials automatically.

Never commit access keys, private keys, Terraform state, or plan files.

## Cleanup

To destroy resources, review the Terraform state and run `terraform destroy` from the same configuration/workspace with the same AWS identity and region. Do not delete state before removing managed resources.
