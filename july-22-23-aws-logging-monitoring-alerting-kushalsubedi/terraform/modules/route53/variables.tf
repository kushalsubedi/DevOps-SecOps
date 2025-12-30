variable "zone_id" {
  description = "The ID of the Route 53 hosted zone"
  type        = string

}

variable "domain" {
  description = "Base domain name like example.com"
  type        = string
}
variable "alb_dns_name" {
  description = "DNS name of the ALB"
  type        = string
}
variable "alb_zone_id" {
  description = "Zone ID of the ALB"
  type        = string
}
