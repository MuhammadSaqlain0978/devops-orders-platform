# Architecture

## Diagram

```mermaid
flowchart LR
    user([Client]) -->|HTTPS 443 / HTTP 80 -> 301| alb

    subgraph AWS["AWS account - one VPC per environment (staging / production)"]
      subgraph public["Public subnets (2 AZs)"]
        alb["Application Load Balancer<br/>ACM certificate<br/>/orders -> TG orders-api<br/>/notify -> TG notify-svc"]
        nat["NAT gateway(s)"]
      end

      subgraph private["Private subnets (2 AZs)"]
        subgraph eks["EKS cluster - managed node group"]
          orders["orders-api pods<br/>(Django + gunicorn)<br/>NodePort 30080"]
          notify["notify-svc pods<br/>(Node.js)<br/>NodePort 30081"]
          fb["Fluent Bit DaemonSet"]
        end
      end

      subgraph dbnet["Database subnets (2 AZs, no internet route)"]
        rds[("RDS MySQL 8.4<br/>encrypted, automated backups<br/>Multi-AZ in production")]
      end

      sm["Secrets Manager<br/>RDS-managed master secret"]
      cw["CloudWatch Logs + Alarms"]
      sns["SNS alerts topic"]
      ecr["ECR (shared, immutable tags)"]
    end

    alb -->|target group: node ASG| orders
    alb -->|target group: node ASG| notify
    orders -->|3306, SG: nodes only| rds
    orders -->|Pod Identity role| sm
    fb --> cw
    cw --> sns
    eks -. pull images .-> ecr
    private -. egress .-> nat

    gha["GitHub Actions"] -->|OIDC, no static keys| ecr
    gha -->|OIDC, env-scoped role, helm| eks
```

## Request flow

1. The client resolves `app.example.com` (Route 53 alias) to the public ALB.
2. Port 80 always answers `301` to HTTPS. Port 443 terminates TLS with an ACM certificate.
3. Listener rules: `/orders` and `/orders/*` forward to the **orders-api** target group,
   `/notify` and `/notify/*` to the **notify-svc** target group. Anything else gets a fixed `404`.
4. Each target group contains the EKS node group's Auto Scaling group (instance targets) on a
   fixed NodePort (30080 / 30081). kube-proxy forwards to a Ready pod of that service.
5. orders-api reads the DB password from Secrets Manager with its own IAM role (EKS Pod Identity)
   and queries RDS MySQL in the database subnets.

## Why ALB -> NodePort instead of the AWS Load Balancer Controller?

The assignment asks for *all* AWS infrastructure in Terraform, with separate target groups and
explicit health checks. Creating the ALB, listeners and target groups in Terraform and attaching
the node group ASG keeps everything in one place and avoids installing and operating an extra
controller in the cluster. The trade-off: one extra kube-proxy hop and the ALB health-checks nodes
rather than individual pods (pod health is handled by Kubernetes readiness probes). With more time
the AWS Load Balancer Controller with `TargetGroupBinding` (IP targets) would register pods directly.

## Security boundaries

| Layer | Control |
|---|---|
| Internet -> ALB | ALB SG allows only 80/443. HTTP redirects to HTTPS (TLS 1.2/1.3 policy). |
| ALB -> nodes | Node SG allows only the two NodePorts, only from the ALB SG. |
| Nodes -> RDS | RDS SG allows 3306 only from the node SG. No public IP, no internet route. |
| Pods -> AWS APIs | EKS Pod Identity. orders-api can read only its DB secret; Fluent Bit can only write to its two log groups. notify-svc has no AWS permissions. |
| CI -> AWS | GitHub OIDC. Plan role is read-only; ECR push role works only from `main`; each environment's deploy role trusts only jobs running in that GitHub Environment and is limited to the `apps` namespace. |
| Secrets | RDS generates and stores the master password in Secrets Manager; it never appears in Git, Terraform code, Terraform state or Kubernetes. |
| Encryption | RDS storage (KMS), EKS secrets (KMS envelope encryption), S3 state (SSE), SNS (KMS), ECR (AES-256), TLS at the ALB. |
