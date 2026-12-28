# Disaster Recovery Runbook

## 1. Terraform state recovery

- S3 remote state bucket has **versioning enabled** and `prevent_destroy = true`.
- To restore a prior state version: list object versions in AWS S3, inspect the corrupted state diff, and copy the known-good version back to `envs/prod/terraform.tfstate`.
- DynamoDB lock table has **Point-in-Time Recovery (PITR)** enabled.

## 2. RDS PostgreSQL point-in-time recovery (PITR)

- `prod` keeps 7 days of automated snapshots + continuous transaction logs in Multi-AZ mode.
- Recovery steps:
  1. Restore DB from snapshot or exact UTC timestamp into a new identifier (`<name>-pg-restored`).
  2. Attach the existing `<name>-pg-sg` security group and subnet group.
  3. Verify row counts and application read checks against the restored endpoint.
  4. Update the app secret / endpoint and decommission the old instance only after verification.

## 3. EKS node or AZ failure

- Managed node group spans 2 AZs with `min_size = 2` in `prod`.
- Combined with `PodDisruptionBudget` and `topologySpreadConstraints` (see `helm-app-starter`), loss of a single AZ keeps pods running on surviving nodes.

## 4. Target objectives (design baseline)

- **RTO:** < 30 minutes (RDS PITR + DNS/secret cutover)
- **RPO:** < 5 minutes (RDS automated transaction log archiving)
