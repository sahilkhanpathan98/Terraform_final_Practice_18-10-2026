# 02 – Dynamic Blocks: Generate Repeated Nested Blocks

## 1. Dynamic block ki zaroorat kyun?

Nested-block example mein humne 22, 80 aur 443 ke liye teen `ingress` blocks manually likhe.

Agar rules bahut saare hon, repeated code likhna difficult ho jaata hai. Dynamic block list/map ke items ke basis par nested blocks generate karta hai.

## 2. Main syntax

```hcl
dynamic "ingress" {
  for_each = var.ingress_rules

  content {
    from_port = ingress.value.port
    to_port   = ingress.value.port
    protocol  = ingress.value.protocol
  }
}
```

- `dynamic "ingress"`: Terraform ko bolo ki `ingress` nested blocks generate karo.
- `for_each`: kis collection ke har item par repeat karna hai.
- `content`: har generated ingress block ke andar kya configuration hogi.
- `ingress.value`: current iteration ka object/value.

## 3. Flow diagram

```text
variables.tf
var.ingress_rules
[ SSH:22, HTTP:80, HTTPS:443 ]
             |
             v
     dynamic "ingress"
             |
             v
          for_each
       3 iterations
             |
     +-------+-------+
     |       |       |
     v       v       v
  value 1  value 2  value 3
   port 22  port 80  port 443
     |       |       |
     v       v       v
 ingress  ingress  ingress
  block 1  block 2  block 3
     +-------+-------+
             |
             v
       ONE Security Group
       containing 3 rules
```

## 4. `ingress.value` ko simple samjho

`for_each` jab first item par hota hai, `ingress.value` first rule ka object hota hai. Next iteration mein second rule, phir third rule.

For example:

```hcl
from_port = ingress.value.port
```

Matlab current rule ke object se `port` ki value lo.

## 5. Dynamic block vs resource-level for_each

| Where used | Result |
|---|---|
| `resource` ke andar `for_each` | Multiple resource instances |
| `dynamic` block ke andar `for_each` | Ek parent resource ke andar multiple nested blocks |

Example:
- Resource-level `for_each` se 3 S3 buckets ban sakte hain.
- Security Group ke dynamic `ingress` block se 1 Security Group ke andar 3 ingress rules ban sakte hain.

## 6. Important

Dynamic block resource create nahi karta. Woh parent resource ke andar repeated nested configuration generate karta hai.

## Interview answer

A dynamic block generates repeated nested blocks from a collection using `for_each`. It helps avoid writing the same nested block multiple times.
