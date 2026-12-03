# Lab 02 — Conditions and Ternary Expressions

## Goal
Use a boolean condition to select one value from two choices.

## Flow
```mermaid
flowchart TD
  A[var input] --> B{condition}
  B -- true --> C[value A]
  B -- false --> D[value B]
  C --> E[Terraform uses selected result]
  D --> E
```

## Working
1. A variable or expression supplies the condition.
2. Terraform evaluates it to `true` or `false`.
3. Ternary syntax selects exactly one branch: `condition ? value_if_true : value_if_false`.
4. The resulting value can be assigned to a local, argument, or output.

## Files
- `conditions.tf`: working examples and variables.

## Practice
Change the boolean input and inspect `terraform plan` or output values. Ternary is an expression—not an imperative `if` statement.
