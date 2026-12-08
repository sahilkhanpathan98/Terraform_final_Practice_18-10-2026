# Jenkins + Terraform: AWS EC2 Provisioning

Beginner practice project: Jenkins runs Terraform to create one EC2 instance in AWS.

## Flow
Developer -> GitHub -> Jenkins Pipeline -> Terraform init/validate/plan -> Manual approval -> Terraform apply -> AWS EC2

## Folder structure
- `Jenkinsfile`: pipeline stages
- `terraform/main.tf`: AWS provider and EC2 resource
- `terraform/variables.tf`: input variables
- `terraform/outputs.tf`: instance details after apply
- `terraform/terraform.tfvars.example`: example variable values (copy to `terraform.tfvars`)
- `.gitignore`: excludes local secrets/state/plans

## Prerequisites
1. AWS account and a region enabled for your project.
2. Jenkins agent/controller execution node with Git, Terraform CLI, and AWS CLI installed.
3. AWS credentials supplied securely to the Jenkins execution node. Prefer an EC2 instance profile/IAM role when Jenkins agent runs on EC2. Never commit access keys.
4. Jenkins node has permissions limited to resources this lab needs (EC2 describe/run/terminate and related tagging; scope appropriately).
5. A valid Amazon Linux AMI ID for your chosen region.
6. Existing default VPC/subnet and default security group, or adapt the Terraform to specify a dedicated subnet and security group.

## Configure
1. In VS Code open this folder.
2. Copy `terraform/terraform.tfvars.example` to `terraform/terraform.tfvars`.
3. Set `ami_id` to a valid AMI in your selected region. This sample uses the default VPC and default security group; adapt if your account has no default VPC.
4. Set `instance_type` to an instance type available and affordable in your region.
5. Push project to a GitHub repository.
6. In Jenkins create a Pipeline job, configure SCM to this repository and branch, script path `Jenkinsfile`.
7. Configure the job/node with secure AWS credentials or instance role. Do not put credentials in Jenkinsfile or Git.

## Pipeline behavior
- Checkout
- `terraform init`
- `terraform fmt -check`
- `terraform validate`
- `terraform plan` saved as `tfplan`
- Manual approval
- `terraform apply tfplan`

The plan artifact is stashed across stages so the apply uses the reviewed plan. For a multi-agent setup, use a remote backend and suitable artifact handling; this simple example assumes the same Jenkins workspace/node for the run.

## Terraform state
For a team/production setup, configure a remote S3 backend with encryption, access controls, and locking appropriate to your Terraform version/backend design. Do not commit `.tfstate` files.

## Cleanup
Destroy only resources created by this lab, after reviewing carefully. Run `terraform destroy` from the same configured backend/workspace and ensure you do not destroy shared resources.

## Troubleshooting
- `terraform: command not found`: install Terraform on the Jenkins execution node and ensure PATH includes it.
- AWS credential error: verify instance profile/credential binding and `aws sts get-caller-identity`.
- Invalid AMI: AMI IDs are regional; use one from the configured region.
- No default VPC: update `main.tf` to use a known subnet and security group.
- Jenkins `sh` step requires a Unix/Linux agent. Windows agents need `bat` or PowerShell equivalents.
