# Lab 01 — Understanding `null_resource`

## Goal
Understand that `null_resource` is Terraform state/lifecycle-managed but does not create an AWS object itself. It is often used to attach provisioner actions or demonstrate trigger-based reruns.

## Flow
```mermaid
flowchart TD
  A[terraform plan/apply] --> B[Evaluate null_resource]
  B --> C{Trigger changed?}
  C -- No --> D[No replacement]
  C -- Yes --> E[Replace null_resource]
  E --> F[Run configured provisioner]
```

## Working
1. `terraform init` downloads required providers (if any).
2. `terraform plan` previews lifecycle changes.
3. `terraform apply` creates the null resource in Terraform state.
4. A trigger value change makes Terraform replace it.
5. If a provisioner is configured, it runs during the relevant create lifecycle.

## Files
- `null_resource.tf`: resource and trigger demonstration.
- `example.txt`: sample file/content used by the exercise.

## Practice
Change the trigger value, run `plan`, observe replacement, then apply. Avoid assuming the null resource is an AWS server—it is not.
