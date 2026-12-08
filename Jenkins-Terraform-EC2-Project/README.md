# Jenkins + Terraform EC2 Pipeline

This project uses a Jenkins Pipeline to run Terraform and create an EC2 instance in AWS.

## Repository layout

```text
Jenkins-Terraform-EC2-Project/
├── Jenkinsfile
├── README.md
├── PROCESS-GUIDE.md
├── .gitignore
└── terraform/
    ├── main.tf
    ├── variables.tf
    ├── terraform.tfvars
    ├── versions.tf
    └── .gitignore
```

## Prerequisites on Jenkins agent

- Java compatible with the installed Jenkins release
- Git
- Terraform
- AWS CLI (used by the pipeline identity check)
- An attached EC2 instance profile/IAM role with permissions required to manage EC2
- Network access to GitHub and AWS APIs

Do not store AWS access keys in this repository or Jenkinsfile. Prefer an EC2 IAM role.

## Pipeline stages

1. Checkout source from SCM.
2. Check Git, Terraform, AWS CLI and AWS identity.
3. Initialize Terraform in `terraform/`.
4. Format-check and validate configuration.
5. Generate a saved Terraform plan.
6. Wait for a human approval.
7. Apply the saved plan.

## Important

- The Jenkins job must check out this project directory as the workspace root for `dir('terraform')` to work.
- Commit `.terraform.lock.hcl` after running `terraform init` locally.
- `terraform.tfstate` and saved plans can contain sensitive information; do not commit them.
- Review the plan before approving. Terraform may create billable AWS resources.
