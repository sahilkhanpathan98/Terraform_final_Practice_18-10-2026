# Lab 03 — Input Variable Validation

## Goal
Prevent invalid configuration values from proceeding into a plan/apply.

## Flow
```mermaid
flowchart TD
  A[Input variable value] --> B[validation condition]
  B --> C{valid?}
  C -- Yes --> D[Continue evaluation / plan]
  C -- No --> E[Helpful error; stop]
```

## Working
1. Terraform receives a variable value from default, `.tfvars`, CLI, or environment.
2. The `validation` block evaluates the rule.
3. If `condition` is true, evaluation continues.
4. If false, Terraform displays `error_message` and rejects the input.

## Files
- `validation.tf`: variable definitions and validation rules.

## Practice
Try valid and invalid values. Validation is for input correctness; it is not a substitute for AWS IAM, network, or runtime checks.
