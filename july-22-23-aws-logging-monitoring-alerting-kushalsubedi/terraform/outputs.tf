
# output "ecs_cluster_name" {
#   value = aws_ecs_cluster.ecs_cluster.name
# }
# output "ecs_task_execution_role_arn" {
#   value = aws_iam_role.ecs_task_execution_role.arn
# }
# output "ecs_task_role_arn" {
#   value = aws_iam_role.ecs_task_role.arn
# }
# output "rds_instance_arn" {
#   value = module.rds.rds_instance_arn
# }
# output "rds_security_group_id" {
#   value = module.rds.rds_security_group_id
# }
# output "ecs_security_group_id" {
#   value = module.rds.ecs_security_group_id
# }
# output "alb_dns_name" {
#   value = module.alb.alb_dns_name
# }
# output "alb_sg_id" {
#   value = module.alb.alb_sg_id
# }
# output "target_group_backend1_arn" {
#   value = module.alb.target_group_backend1_arn
# }
# output "target_group_backend2_arn" {
#   value = module.alb.target_group_backend2_arn
# }
# output "frontend_static_site_bucket_name" {
#   value = module.frontend_static_site.bucket_name
# }
# output "frontend_static_site_domain" {
#   value = module.frontend_static_site.custom_domain
# }
# output "route53_record_name" {
#   value = module.route53_subdomains.record_name
# }
# output "route53_zone_id" {
#   value = module.route53_subdomains.zone_id
# }
# output "route53_alb_dns_name" {
#   value = module.route53_subdomains.alb_dns_name
# }

output "log_group_name" {
  value = module.logging.log_group_name
}
