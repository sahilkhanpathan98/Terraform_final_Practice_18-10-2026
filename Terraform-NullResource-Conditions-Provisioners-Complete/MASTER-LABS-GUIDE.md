# MASTER GUIDE — Terraform Null Resource, Conditions & Provisioners

> Beginner-friendly guide: each lab is isolated, has its own README, and can be studied independently. Start here, then open the lab README before running its `.tf` files.

## Learning roadmap

| Lab | Topic | What you learn |
|---|---|---|
| 01 | `null_resource` | Terraform resource with no cloud object; triggers and provisioner lifecycle |
| 02 | Conditions & ternary | Choose a value based on true/false condition |
| 03 | Variable validation | Reject invalid user inputs before deployment |
| 04 | Conditional `count` | Create zero or one/many resources depending on a condition |
| 05 | Timestamp triggers | Force a null resource to rerun when timestamp trigger changes |
| 06 | File + remote-exec + local-exec | Copy a local shell script to EC2, run it remotely, then print locally |

## Recommended study sequence

```mermaid
flowchart TD
  A[Open MASTER GUIDE] --> B[Lab 01: null_resource]
  B --> C[Lab 02: condition / ternary]
  C --> D[Lab 03: validation]
  D --> E[Lab 04: count condition]
  E --> F[Lab 05: timestamp trigger]
  F --> G[Lab 06: provisioner end-to-end]
  G --> H[Review interview notes and troubleshooting]
```

## How to use this project in VS Code

1. Extract the ZIP.
2. Open the extracted root folder in VS Code.
3. Read this file first.
4. Open one `labs/NN-.../README.md` at a time.
5. Run Terraform only in the lab folder you are practicing.
6. For labs that need AWS, configure credentials and supply valid inputs.
7. After practice, destroy lab resources where applicable.

**Important:** Do not run every lab from the root. Terraform commands operate on the current working directory; enter the specific lab folder first.

## Concepts and execution flows

### Lab 01 — `null_resource`

A `null_resource` is a Terraform-managed lifecycle wrapper; it does not create an AWS EC2/RDS resource by itself. It can run provisioners or react to trigger values.

```mermaid
flowchart TD
  A[terraform plan] --> B{Trigger values changed?}
  B -- No --> C[No replacement / no provisioner rerun]
  B -- Yes --> D[ null_resource replacement ]
  D --> E[Provisioner executes]
```

### Lab 02 — Condition and ternary

A condition evaluates to `true` or `false`; ternary selects one of two expressions.

```mermaid
flowchart TD
  A[Input variable] --> B{Condition}
  B -- true --> C[Choose true expression]
  B -- false --> D[Choose false expression]
  C --> E[Selected value used by configuration]
  D --> E
```

Syntax: `condition ? value_if_true : value_if_false`

### Lab 03 — Variable validation

Validation checks the input value during Terraform evaluation and stops with a helpful error if the rule is false.

```mermaid
flowchart TD
  A[User supplies variable] --> B[Terraform evaluates validation]
  B --> C{Rule passes?}
  C -- Yes --> D[Continue plan]
  C -- No --> E[Show validation error; stop]
```

### Lab 04 — Conditional count

`count` controls how many instances Terraform manages. A boolean commonly becomes `1` or `0`.

```mermaid
flowchart TD
  A[enable_resource variable] --> B{true?}
  B -- Yes --> C[count = 1: create instance]
  B -- No --> D[count = 0: create none]
```

### Lab 05 — Timestamp trigger

A timestamp trigger is deliberately changing input. That difference can cause the null resource to be replaced and its provisioner to run again. It is useful for demonstrating reruns, but can create noisy, repeat-every-apply behavior.

```mermaid
flowchart TD
  A[Terraform evaluates timestamp] --> B[Trigger value differs]
  B --> C[null_resource replacement]
  C --> D[Provisioner reruns]
  D --> E[Next apply evaluates a new timestamp]
```

### Lab 06 — Local shell file → EC2 → execute

This is the end-to-end provisioner lab. Terraform creates a runner EC2, connects over SSH, uploads `scripts/setup.sh`, runs it on the remote EC2, and only then executes the local echo provisioner.

```mermaid
sequenceDiagram
  participant T as Terraform on workstation
  participant A as AWS API
  participant E as EC2 runner
  T->>A: Create security group and EC2
  A-->>T: Instance details
  T->>E: SSH connection
  T->>E: file provisioner uploads setup.sh
  T->>E: remote-exec chmod + execute script
  E-->>T: Exit status
  T->>T: local-exec echo (local machine)
```

**Key distinction:** `file` copies; `remote-exec` executes on EC2; `local-exec` executes on the machine running Terraform.

## Lab isolation and prerequisites

- Labs 01–05 are concept demonstrations; check each README for exact command sequence.
- Lab 06 creates AWS resources and requires AWS credentials, VPC/subnet, AMI, EC2 key pair/private key, SSH username, and your public IP in `/32` CIDR form.
- Lab 06's sample shell script is designed for Amazon Linux 2023 (`dnf`). Adapt it for Ubuntu if needed.
- Provisioners are generally a last resort. Prefer cloud-init/user data, AWS Systems Manager, Ansible, or purpose-built deployment tooling when appropriate.
- Never commit private keys, real passwords, or secret `.tfvars` files.
- `depends_on` establishes Terraform ordering, not guaranteed SSH/service readiness; use appropriate readiness checks/retries for robust automation.

## Cleanup

For a lab that created managed resources, from that lab's directory:

```bash
terraform destroy
```

Review the plan and confirm. Do not run destroy from a directory containing unrelated state.

## Interview quick recap

- `null_resource`: lifecycle wrapper, not a cloud resource.
- `triggers`: values whose changes cause replacement and provisioner rerun.
- `file`: transfers a local file to remote host.
- `remote-exec`: runs commands on remote host through connection.
- `local-exec`: runs command on Terraform runner.
- `validation`: validates variable input.
- ternary: `condition ? true_value : false_value`.
- conditional count: `condition ? 1 : 0`.
- timestamp: forces change/rerun behavior; use carefully.
