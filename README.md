# aws-platform-infra

[![ci](https://github.com/qwertqaze102-prog/aws-platform-infra/actions/workflows/ci.yml/badge.svg)](https://github.com/qwertqaze102-prog/aws-platform-infra/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-10b981?style=flat-square)](./LICENSE)

Production-oriented AWS infrastructure baseline in Terraform (`>= 1.6`, `aws ~> 6.75`) with **multi-environment layouts (`dev` / `prod`)**, **keyless GitHub Actions OIDC**, **EKS IRSA (EBS CSI, External Secrets, ALB Controller)**, **Karpenter node autoscaling**, **VPC Flow Logs**, **zero-NAT S3 Gateway Endpoint**, **CloudWatch Alarms + Dashboard**, and a **strict Trivy CI gate**. Designed as a validated reference architecture ready to point at a real AWS account (no static keys or secrets).

## Architecture

```mermaid
flowchart LR
    GHA["GitHub Actions<br/>OIDC (no static keys)"] --> IAM["IAM Deploy Role<br/>main branch only"]
    IAM --> STATE["S3 State (encrypted)<br/>+ DynamoDB Lock (PITR)"]
    IAM --> VPC["VPC (2 AZs)<br/>Flow Logs + S3 GW EP"]
    VPC --> EKS["EKS 1.31<br/>KMS + IMDSv2 + private API"]
    EKS --> IRSA["IRSA Roles<br/>EBS CSI + External Secrets"]
    VPC --> RDS["RDS PostgreSQL 16<br/>Multi-AZ + Secrets Manager"]
    RDS --> CW["CloudWatch Dashboard<br/>+ KMS SNS Alarms"]
    IAM --> ECR["ECR<br/>immutable + scan_on_push"]
```

## Modules & environments

| Path | Description |
| :--- | :--- |
| `bootstrap/` | Versioned/encrypted S3 remote state bucket, DynamoDB lock table (PITR), GitHub Actions OIDC provider, and least-privilege IAM deploy role |
| `modules/vpc/` | Multi-AZ VPC, public/private subnets, IGW, NAT Gateway, **S3 Gateway Endpoint**, and **VPC Flow Logs** (30-day retention) |
| `modules/eks/` | EKS 1.31 cluster with KMS secret encryption, full control-plane logs, private API endpoint, IMDSv2-enforced managed node group (`ON_DEMAND`/`SPOT`) |
| `modules/eks-irsa/` | Cluster OIDC provider + scoped IAM roles for **EBS CSI Driver** and **External Secrets Operator** |
| `modules/rds/` | PostgreSQL 16 in private subnets, `manage_master_user_password = true`, configurable Multi-AZ & retention, CloudWatch logs, SG scoped to EKS |
| `modules/observability/` | KMS-encrypted SNS alert topic, RDS CPU/storage/connections CloudWatch Alarms, and CloudWatch overview dashboard |
| `modules/ecr/` | Immutable ECR repositories with `scan_on_push = true` and untagged image lifecycle expiry |
| `envs/dev/` | Cost-optimized environment (`SPOT` `t3.small`, single-AZ `db.t4g.micro`, 3-day retention) |
| `envs/prod/` | HA environment (`ON_DEMAND` `t3.medium`, Multi-AZ `db.t4g.small`, 7-day retention, deletion protection) |

## Docs

- [Architecture & Security Design](./docs/architecture.md)
- [Disaster Recovery Runbook](./docs/dr-runbook.md)
- [FinOps & Cost Controls](./docs/finops.md)

## Quick checks

```bash
make fmt
make validate
make lint
make scan
```

## CI/CD

- **CI ([`.github/workflows/ci.yml`](./.github/workflows/ci.yml)):** `terraform fmt -check`, `terraform validate`, `tflint --recursive` across `bootstrap`, `envs/dev`, and `envs/prod`, plus `trivy config`.
- **Deploy ([`.github/workflows/deploy.yml`](./.github/workflows/deploy.yml)):** manual `workflow_dispatch` selecting `dev` or `prod`, authenticating via OIDC (`vars.AWS_DEPLOY_ROLE_ARN`).

## Related

Part of the **[devops-portfolio-hub](https://github.com/qwertqaze102-prog/devops-portfolio-hub)** engineering suite.

## License

[MIT](./LICENSE)
