variable "kushal_user" {
  description = "Name of the user (used for tagging and naming)"
  type        = string
}

variable "vpc_name" {
  description = "The name tag of the VPC to look up"
  type        = string
}

variable "subnet_name" {
  description = "The name tag of the public subnet"
  type        = string
}

variable "private_subnet_ids" {
  description = "List of private subnet IDs for the RDS instance"
  type        = list(string)
}

variable "key_pair_name" {
  description = "EC2 key pair name"
  type        = string
}

# variable "ssh_prefix_list_id" {
#   description = "Prefix list ID for SSH access (e.g., your IP-managed prefix list)"
#   type        = string
# }

variable "ami_id" {
  description = "AMI ID to use for EC2 instance"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
}

variable "availability_zone" {
  description = "Availability Zone for EC2 and EBS volume"
  type        = string
}

# variable "volume_size" {
#   description = "Size of the EBS volume in GiB"
#   type        = number
# }
#
# variable "volume_type" {
#   description = "EBS volume type (e.g., gp2, gp3)"
#   type        = string
# }
#
# variable "iops" {
#   description = "Provisioned IOPS for the EBS volume (only required for io1/io2/gp3)"
#   type        = number
# }

variable "Name" {
  type = string
  default ="Kushal"

}
variable "vpc_id" {
  type = string
  default = "vpc-0b264089866467daa"

}
variable "region" {
  type = string
  default = "us-east-1"

}
variable "Creator"{
  type = string
  default = "kushal subedi"
}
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
