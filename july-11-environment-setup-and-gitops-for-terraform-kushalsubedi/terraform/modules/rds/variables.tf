variable "db_user_name" {
  description = "Master username for RDS"
  type        = string
  sensitive   = true
}

variable "db_password" {
  description = "Master password for RDS"
  type        = string
  sensitive   = true
}

variable "db_port" {
  description = "Port for PostgreSQL (default 5432)"
  type        = number
  default     = 5432
}
variable "private_route_table_ids" {
description = "private route tables"
  type        = list(string)
default = ["rtb-047eeeec64a25a351"]


}
