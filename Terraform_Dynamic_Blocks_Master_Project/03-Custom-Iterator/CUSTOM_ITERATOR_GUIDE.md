# 03 – Custom Iterator: Give the Iterator Your Own Name

## 1. Default iterator kya hota hai?

Agar hum likhte hain:

```hcl
dynamic "ingress" {
  for_each = var.ingress_rules

  content {
    from_port = ingress.value.port
  }
}
```

Terraform default iterator name `ingress` rakhta hai, kyunki dynamic block ka label `ingress` hai.

## 2. Custom iterator kya karta hai?

Hum iterator ka naam khud choose kar sakte hain:

```hcl
dynamic "ingress" {
  for_each = var.ingress_rules
  iterator = rule

  content {
    from_port = rule.value.port
  }
}
```

Ab iterator ka naam `rule` hai. Isliye `ingress.value` ki jagah `rule.value` likhenge.

## 3. Flow diagram

```text
dynamic "ingress"
        |
        v
 iterator = rule
        |
        v
 for_each = var.ingress_rules
        |
        v
   current item
        |
        v
    rule.value
        |
        v
 content block uses rule.value.port
        |
        v
 Terraform generates ingress blocks
```

## 4. Important points

- `iterator` optional hai; use na karein toh default name dynamic block label hota hai.
- `iterator = rule` likhne ke baad content ke andar `rule.value` use karna hai.
- Naam `rule`, `port`, `item` ya koi meaningful identifier ho sakta hai.
- Custom iterator sirf iterator ka naam change karta hai. Rules ki count, values ya resource count change nahi hoti.
- `iterator = rule` mein `rule` ko quotes mein nahi likhte.

## 5. Quick comparison

| Configuration | Content mein reference |
|---|---|
| No custom iterator: `dynamic "ingress"` | `ingress.value` |
| `iterator = rule` | `rule.value` |
| `iterator = port_rule` | `port_rule.value` |

## 6. Mini practice

Agar code mein `iterator = xyz` hai, toh content ke andar current item ko kaise access karoge?

**Answer:** `xyz.value`

## Interview answer

A custom iterator allows us to choose our own iterator name in a Terraform dynamic block. If we set `iterator = rule`, we access the current item using `rule.value` instead of the default iterator name.
