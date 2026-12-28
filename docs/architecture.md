# Architecture & Security Design

## Design principles

- **No static AWS keys:** GitHub Actions authenticates solely through OIDC (`sts:AssumeRoleWithWebIdentity`) restricted to `main` branch refs.
- **No public worker or DB surface:** EKS nodes, EKS private API endpoint, and RDS PostgreSQL sit exclusively in private subnets across two AZs.
- **Least-privilege workload IAM (IRSA):** separate IAM roles bound to exact Kubernetes `ServiceAccount` subjects for `ebs-csi-controller-sa` and `external-secrets`.
- **Encryption at rest everywhere:** S3 remote state (AES256), DynamoDB lock table (SSE + PITR), EKS secrets (KMS with annual rotation), gp3 root volumes (encrypted), RDS storage (encrypted), SNS alerts topic (KMS with annual rotation), ECR (AES256).
- **Network visibility:** VPC Flow Logs capture `ALL` traffic into CloudWatch Logs with 30-day retention.
- **Zero-NAT S3 path:** S3 Gateway Endpoint keeps container layer pulls and backup transfers off the paid NAT Gateway.

## Environment matrix

| Setting | `envs/dev` | `envs/prod` |
| :--- | :--- | :--- |
| EKS node capacity | `SPOT` (`t3.small`, 1–2) | `ON_DEMAND` (`t3.medium`, 2–4) |
| RDS instance | `db.t4g.micro` | `db.t4g.small` |
| RDS Multi-AZ | `false` | `true` |
| Backup retention | `3` days | `7` days |
| Deletion protection | `false` | `true` |
| ECR repositories | `opsforge-api`, `opsforge-worker` | all 4 portfolio images |
