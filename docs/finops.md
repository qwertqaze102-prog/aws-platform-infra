# FinOps & Cost Controls

Key cost-saving decisions built directly into the Terraform modules:

1. **S3 Gateway Endpoint (`modules/vpc`):** Free AWS Gateway endpoint routes S3 and ECR image-layer traffic off the NAT Gateway, avoiding per-GB NAT data processing fees.
2. **Spot capacity in dev (`envs/dev`):** Uses `SPOT` `t3.small` nodes (1–2) instead of `ON_DEMAND`, typically cutting non-prod compute spend by 60–70%.
3. **Single-AZ dev database (`envs/dev`):** Runs `db.t4g.micro` with `multi_az = false` and 3-day backup retention; `prod` scales to Multi-AZ `db.t4g.small` with 7-day retention.
4. **ECR lifecycle policy (`modules/ecr`):** Expires untagged images older than 14 days automatically to prevent unbounded registry storage growth.
5. **Log retention (`modules/vpc`):** Caps VPC Flow Logs at 30 days in CloudWatch Logs instead of retaining indefinitely.
6. **Single NAT Gateway baseline:** Uses one NAT Gateway in the starter layout; add one per AZ if strict cross-AZ egress resilience justifies the extra hourly charge.
