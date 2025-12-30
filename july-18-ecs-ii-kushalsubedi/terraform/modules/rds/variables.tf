variable "kushal_user" {
  description = "User identifier suffix"
  type        = string
}

variable "db_port" {
  description = "PostgreSQL port"
  type        = number
  default     = 5432
}

variable "private_subnet_ids" {
  description = "List of private subnet IDs"
  type        = list(string)
}

variable "rds_kms_key_arn" {
  description = "ARN of KMS key for RDS encryption"
  type        = string
}

variable "db_user_name" {
  description = "Database username"
  type        = string
  default     = "postgres"
}

variable "db_password" {
  description = "Database password"
  type        = string
  sensitive   = true
}

variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

variable "sg_id" {
  description = "Security group ID for ECS tasks"
  type        = string
}
