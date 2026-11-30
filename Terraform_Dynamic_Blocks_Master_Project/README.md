# Terraform Dynamic Blocks – Master Practice Project

A beginner-friendly VS Code project to understand **nested blocks**, **dynamic blocks**, and **custom iterators** in Terraform.

## Project structure

```text
Terraform_Dynamic_Blocks_Master_Project/
│
├── README.md
├── 01-Nested-Blocks/
│   ├── main.tf
│   └── NESTED_BLOCKS_GUIDE.md
│
├── 02-Dynamic-Blocks/
│   ├── main.tf
│   ├── variables.tf
│   └── DYNAMIC_BLOCKS_GUIDE.md
│
└── 03-Custom-Iterator/
    ├── main.tf
    ├── variables.tf
    └── CUSTOM_ITERATOR_GUIDE.md
```

## Learning sequence

1. Open `01-Nested-Blocks` and understand how multiple `ingress` blocks are written manually.
2. Open `02-Dynamic-Blocks` and see how Terraform generates those nested blocks from a list.
3. Open `03-Custom-Iterator` and learn how to rename the default iterator.

## Important difference

| Concept | What it does |
|---|---|
| Nested block | A block placed inside a resource, such as `ingress` inside a security group |
| Dynamic block | Generates repeated nested blocks automatically |
| Custom iterator | Changes the iterator's name inside a dynamic block |

**Remember:** One security group resource can contain multiple ingress rules. A dynamic block does not create multiple security group resources.

## Before running

- Install Terraform or OpenTofu and the AWS CLI.
- Configure AWS credentials, for example with your `sahil` profile.
- These examples create an AWS Security Group. Running `terraform apply` can create billable/cloud resources and requires an appropriate VPC/security-group configuration.
- The examples use the default VPC in `ap-south-1`. If your account has no default VPC, set `vpc_id` to an existing VPC ID in `terraform.tfvars`.

## Useful commands

```bash
terraform init
terraform fmt
terraform validate
terraform plan
terraform apply
terraform destroy
```

Run commands from one numbered practice folder at a time.
