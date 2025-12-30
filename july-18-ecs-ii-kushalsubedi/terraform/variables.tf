variable "region" {
  default = "us-east-1"
}
variable "kushal_user" {
  default = "kushalsubedi"
}
variable "vpc_id" {
  default = "vpc-0b264089866467daa"
}
variable "alb_certificate_arn" {
  default = "arn:aws:acm:us-east-1:702865854817:certificate/c429f276-7925-481f-b20e-b7964b8b63fb"
}
variable "rds_kms_key_arn" {
  default = "arn:aws:kms:us-east-1:702865854817:key/31afcc52-5de4-419f-ad18-637b52e542f2"
}
variable "db_port" {
  default = 5432
}
variable "db_user_name" {
  default = "postgres"
}
variable "db_password" {
  default = "P_ssw0rd123"
}
variable "public_subnet_ids" {
  type = list(string)
}
variable "private_subnet_ids" {
  type = list(string)
}
variable "domain" {
  default = "kushalsubedi.devsecops.prajeshpradhan.com.np"
}
variable "frontend_bucket_name" {
  default = "kushal-frontend-static-site"
}
variable "route53_zone_id" {
  default = "Z0136116163SKEZDXFZ5"
}
variable "db_host" {
  default = "postgres-kushalsubedi.cmfqow4ewt10.us-east-1.rds.amazonaws.com"
}
variable "clerk_publishable_key" {
  default = "pk_test_bWFzdGVyLWFpcmVkYWxlLTU4LmNsZXJrLmFjY291bnRzLmRldiQ"
}
variable "clerk_secret_key" {
  default = "sk_test_MXnoSkWwo7j9ZM5mmBWlTksHaMmsXo5flIuiQdim7d"
}
variable "frontend_url" {
  default = "https://kushalsubedi.devsecops.prajeshpradhan.com.np"
}
variable "log_group" {
  default = "/ecs/kushalsubedi"
}
variable "subnet_ids" {
  type = list(string)
  default = [
    "subnet-0107e7ec8f1ff8dc6",
    "subnet-092775186223b72ed",
    "subnet-08d47f32b9526825b"
  ]
}
variable "tags" {
  type = map(string)
  default = {
    Name    = "kushal"
    Creator = "kushalsubedi"
  }
}
variable "cluster_name" {
  default = "kushalsubedi-cluster"
}
