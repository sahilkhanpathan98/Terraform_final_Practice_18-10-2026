# Lab 05 — Timestamp Triggers

## Goal
Observe how a changing timestamp trigger can cause a `null_resource` to be replaced and provisioners to rerun.

## Flow
```mermaid
flowchart TD
  A[Evaluate timestamp trigger] --> B{Trigger changed from state?}
  B -- Yes --> C[Replace null_resource]
  C --> D[Provisioner runs]
  B -- No --> E[No replacement]
  D --> F[Next apply: fresh timestamp]
```

## Working
1. Terraform evaluates the trigger expression.
2. It compares the current trigger map with the value stored in state.
3. A difference marks the null resource for replacement.
4. Its create-time provisioner runs again.
5. Because a fresh timestamp changes, this pattern can make reruns happen on every apply.

## Files
- `triggers.tf`: timestamp trigger example.

## Caution
This is useful for learning and intentionally forcing an action, but is often undesirable in production because it makes plans noisy and can repeatedly execute side effects. Prefer a meaningful trigger such as a file hash or version identifier when rerun should occur only on content change.
