variable "aws_region" {
  type        = string
  description = "AWS region"
  default     = "eu-central-1"
}

variable "name" {
  type        = string
  description = "Environment resource prefix"
  default     = "platform-prod"
}

variable "azs" {
  type        = list(string)
  description = "Availability zones"
  default     = ["eu-central-1a", "eu-central-1b"]
}

variable "vpc_cidr" {
  type    = string
  default = "10.20.0.0/16"
}

variable "public_subnet_cidrs" {
  type    = list(string)
  default = ["10.20.1.0/24", "10.20.2.0/24"]
}

variable "private_subnet_cidrs" {
  type    = list(string)
  default = ["10.20.10.0/24", "10.20.11.0/24"]
}

variable "ecr_repositories" {
  type    = list(string)
  default = ["opsforge-api", "opsforge-worker", "nginx-slo-exporter", "pg-backup-ops"]
}

variable "alert_email" {
  type        = string
  description = "Optional SNS email subscription for CloudWatch alarms"
  default     = ""
}
