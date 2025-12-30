
resource "aws_cloudwatch_log_group" "ecs_log_group" {
  name              = "/ecs/kushalsubedi"
  retention_in_days = 7

  tags = {
    Environment = "dev"
    Owner       = "kushalsubedi"
  }
}

resource "aws_cloudwatch_log_metric_filter" "app_error_metric" {
  name           = "AppErrorCount"
  log_group_name = aws_cloudwatch_log_group.ecs_log_group.name
  pattern        = "error"

  metric_transformation {
    name      = "AppErrorCount"
    namespace = "ECSLogs"
    value     = "1"
  }
}
variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}
variable "ecs_cluster_name" {
  description = "ECS Cluster Name"
  type        = string
  default     = "kushalsubedi-cluster"

}

variable "ecs_service_name" {
  description = "ECS Service Name"
  type        = string
  default     = "kushalsubedi-service"

}
variable "alb_arn_suffix" {
  description = "Suffix for ALB ARN"
  type        = string
  default     = "kushalsubedi-alb"
}

resource "aws_cloudwatch_metric_alarm" "app_error_alarm" {
  alarm_name          = "ECSAppErrorAlarm"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = aws_cloudwatch_log_metric_filter.app_error_metric.metric_transformation[0].name
  namespace           = "ECSLogs"
  period              = 300
  statistic           = "Sum"
  threshold           = 2
  alarm_description   = "Alarm when application errors exceed 2 in 5 minutes"
  treat_missing_data  = "notBreaching"

  alarm_actions = [aws_sns_topic.app_alerts.arn]
  ok_actions    = [aws_sns_topic.app_alerts.arn]
}
resource "aws_sns_topic" "app_alerts" {
  name = "app-alerts"
}

resource "aws_sns_topic_subscription" "email_alert" {
  topic_arn = aws_sns_topic.app_alerts.arn
  protocol  = "email"
  endpoint  = "kushalsubedi55@gmail.com"
}

resource "aws_sns_topic_policy" "default" {
  arn = aws_sns_topic.app_alerts.arn

  policy = data.aws_iam_policy_document.sns_topic_policy.json
}

resource "aws_cloudwatch_dashboard" "ecs_app_dashboard" {
  dashboard_name = "ecs-app-dashboard"

  dashboard_body = jsonencode({
    widgets = [
      # 1. App Error Count
      {
        type   = "metric"
        x      = 0
        y      = 0
        width  = 12
        height = 6
        properties = {
          title = "App Error Count"
          metrics = [
            ["ECSLogs", aws_cloudwatch_log_metric_filter.app_error_metric.metric_transformation[0].name]
          ]
          period  = 300
          stat    = "Sum"
          region  = var.aws_region
          view    = "timeSeries"
          stacked = false
          annotations = {
            horizontal = [
              {
                label = "Error Threshold"
                value = 2
                color = "#ff0000"
                fill  = "below"
              }
            ]
          }
        }
      },

      # 2. ECS CPU Utilization
      {
        type   = "metric"
        x      = 12
        y      = 0
        width  = 12
        height = 6
        properties = {
          title = "ECS CPU Utilization"
          metrics = [
            ["AWS/ECS", "CPUUtilization", "ClusterName", var.ecs_cluster_name, "ServiceName", var.ecs_service_name]
          ]
          stat    = "Average"
          period  = 300
          region  = var.aws_region
          view    = "timeSeries"
          stacked = false
        }
      },

      # 3. ECS Memory Utilization
      {
        type   = "metric"
        x      = 0
        y      = 6
        width  = 12
        height = 6
        properties = {
          title = "ECS Memory Utilization"
          metrics = [
            ["AWS/ECS", "MemoryUtilization", "ClusterName", var.ecs_cluster_name, "ServiceName", var.ecs_service_name]
          ]
          stat    = "Average"
          period  = 300
          region  = var.aws_region
          view    = "timeSeries"
          stacked = false
        }
      },

      # 4. ALB 5xx Error Count (if behind an ALB)
      {
        type   = "metric"
        x      = 12
        y      = 6
        width  = 12
        height = 6
        properties = {
          title = "ALB 5xx Errors"
          metrics = [
            ["AWS/ApplicationELB", "HTTPCode_ELB_5XX_Count", "LoadBalancer", var.alb_arn_suffix]
          ]
          stat   = "Sum"
          period = 300
          region = var.aws_region
          view   = "timeSeries"
        }
      },

      # 5. Task Count (running vs desired)
      {
        type   = "metric"
        x      = 0
        y      = 12
        width  = 24
        height = 6
        properties = {
          title = "Running vs Desired Tasks"
          metrics = [
            ["AWS/ECS", "RunningTaskCount", "ClusterName", var.ecs_cluster_name, "ServiceName", var.ecs_service_name],
            [".", "DesiredTaskCount", ".", var.ecs_cluster_name, ".", var.ecs_service_name]
          ]
          stat   = "Average"
          period = 300
          region = var.aws_region
          view   = "timeSeries"
        }
      }
    ]
  })
}


data "aws_iam_policy_document" "sns_topic_policy" {
  policy_id = "__default_policy_ID"

  statement {
    actions = [
      "SNS:Subscribe",
      "SNS:SetTopicAttributes",
      "SNS:RemovePermission",
      "SNS:Receive",
      "SNS:Publish",
      "SNS:ListSubscriptionsByTopic",
      "SNS:GetTopicAttributes",
      "SNS:DeleteTopic",
      "SNS:AddPermission",
    ]

    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["cloudwatch.amazonaws.com"]
    }

    resources = [
      aws_sns_topic.app_alerts.arn,
    ]

    sid = "__default_statement_ID"
  }
}

