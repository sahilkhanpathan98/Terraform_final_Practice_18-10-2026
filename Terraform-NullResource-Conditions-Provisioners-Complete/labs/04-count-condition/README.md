# Lab 04 — Conditional `count`

## Goal
Use an expression to decide whether Terraform should manage zero or one resource (or more).

## Flow
```mermaid
flowchart TD
  A[enable variable] --> B{true?}
  B -- Yes --> C[count = 1]
  B -- No --> D[count = 0]
  C --> E[Terraform manages one instance]
  D --> F[Terraform manages no instances]
```

## Working
1. A boolean input represents whether a resource is enabled.
2. `count = var.enable ? 1 : 0` evaluates to one or zero.
3. `count = 1` means one indexed instance; `count = 0` means none.
4. When toggling from 1 to 0, Terraform plans to destroy the managed instance.

## Files
- `count.tf`: conditional count example.

## Practice
Toggle the variable and review the plan before applying. Count-based resources are addressed with indexes such as `resource.example[0]`.
