# aws-platform-infra

[![ci](https://github.com/qwertqaze102-prog/aws-platform-infra/actions/workflows/ci.yml/badge.svg)](https://github.com/qwertqaze102-prog/aws-platform-infra/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-10b981?style=flat-square)](./LICENSE)

Reusable AWS infrastructure baseline in Terraform (`>= 1.6`, `aws ~> 5.0`) with keyless GitHub Actions OIDC deployment. Designed as a validated reference layout ready to point at a real AWS account (no hardcoded keys or secrets).

## Architecture

```mermaid
flowchart LR
    GHA["GitHub Actions<br/>OIDC (no static keys)"] --> IAM["IAM Deploy Role<br/>main branch only"]
    IAM --> STATE["S3 State (encrypted)<br/>+ DynamoDB Lock"]
    IAM --> VPC["VPC (2 AZs)<br/>public + private subnets"]
    VPC --> EKS["EKS 1.31<br/>KMS + IMDSv2 + private API"]
    VPC --> RDS["RDS PostgreSQL 16<br/>Multi-AZ + Secrets Manager"]
    IAM --> ECR["ECR<br/>immutable + scan_on_push"]
```

## Layout

| Path | Description |
| :--- | :--- |
| `bootstrap/` | S3 remote state bucket (versioned, encrypted, public access blocked), DynamoDB lock table, GitHub Actions OIDC provider, and IAM deploy role |
| `modules/vpc/` | Multi-AZ VPC, public/private subnets, IGW, NAT Gateway, and route tables |
| `modules/eks/` | EKS 1.31 cluster with KMS secret encryption, control plane logs, private API endpoint, and managed node group enforcing IMDSv2 and encrypted gp3 volumes |
| `modules/rds/` | Multi-AZ PostgreSQL 16 in private subnets, `manage_master_user_password = true`, deletion protection, CloudWatch logs, SG scoped to EKS |
| `modules/ecr/` | Immutable ECR repositories with `scan_on_push = true` and untagged image lifecycle expiry |
| `envs/prod/` | Production root composition wiring all four modules |
| `.github/workflows/ci.yml` | `terraform fmt -check`, `terraform validate`, `tflint`, and Trivy config scan |
| `.github/workflows/deploy.yml` | Manual OIDC-authenticated `plan` / `apply` workflow (`vars.AWS_DEPLOY_ROLE_ARN`) |

## Usage

1. Apply `bootstrap/` once in your AWS account (providing a globally unique `state_bucket_name`).
2. Uncomment the `backend "s3"` block in `envs/prod/providers.tf` with the created bucket name.
3. Copy `envs/prod/terraform.tfvars.example` to `envs/prod/terraform.tfvars` and adjust values.
4. Set repository variable `AWS_DEPLOY_ROLE_ARN` (and optionally `AWS_REGION`) to run `.github/workflows/deploy.yml` without static AWS credentials.

## Local validation

```bash
terraform fmt -check -recursive
(cd bootstrap && terraform init -backend=false && terraform validate)
(cd envs/prod && terraform init -backend=false && terraform validate)
```

## Related

Part of the **[devops-portfolio-hub](https://github.com/qwertqaze102-prog/devops-portfolio-hub)** engineering suite.

## License

[MIT](./LICENSE)
