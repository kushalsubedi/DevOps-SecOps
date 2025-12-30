variable "kushal_user" {
  type = string
}

variable "public_subnet_ids" {
  type = list(string)
}

variable "vpc_id" {
  type = string
}

variable "alb_certificate_arn" {
  type = string
}

variable "domain" {
  description = "Base domain name like example.com"
  type        = string
}
