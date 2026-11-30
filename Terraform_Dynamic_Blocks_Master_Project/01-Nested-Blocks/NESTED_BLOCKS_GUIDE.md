# 01 – Nested Blocks: Repeated Rules Inside One Resource

## 1. Nested block kya hota hai?

Jab kisi resource ke andar doosra block likha hota hai, use nested block kehte hain.

Example: `aws_security_group` resource ke andar `ingress` block likhte hain.

- `aws_security_group` = main resource
- `ingress` = andar ka nested block
- Har `ingress` block = ek inbound rule

## 2. Code ko samjho

```hcl
resource "aws_security_group" "web" {
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
```

Yahan ek Security Group resource hai, lekin uske andar do ingress rules hain.

## 3. Flow diagram

```text
Terraform configuration
          |
          v
aws_security_group.web
          |
          +----------------------+
          |                      |
          v                      v
     ingress block 1        ingress block 2
       Port 22                Port 80
          |                      |
          +----------+-----------+
                     |
                     v
          ONE Security Group
          with TWO inbound rules
```

## 4. Is approach ki limitation

Agar 20 ports allow karne hain, toh manually 20 `ingress` blocks likhne padenge. Repeated code badh jaata hai.

Isi repetition ko reduce karne ke liye next folder mein **dynamic block** use karenge.

## 5. Yaad rakho

Nested block khud koi separate Terraform resource nahi hota. Woh parent resource ke andar configuration ka ek part hota hai.

## Interview answer

A nested block is a block defined inside another Terraform block. For example, `ingress` is a nested block inside an AWS security group resource and defines an inbound rule.
