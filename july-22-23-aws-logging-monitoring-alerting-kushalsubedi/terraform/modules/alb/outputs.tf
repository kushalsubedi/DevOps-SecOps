output "alb_dns_name" {
  value = aws_lb.alb.dns_name
}

output "alb_sg_id" {
  value = aws_security_group.ecs_sg.id
}

output "target_group_backend1_arn" {
  value = aws_lb_target_group.tg_backend1.arn
}

output "target_group_backend2_arn" {
  value = aws_lb_target_group.tg_backend2.arn
}
output "alb_zone_id" {
  value = aws_lb.alb.zone_id
}
