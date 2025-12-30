
### 1. Use your own application from app-development-class.
       - Maintain  log levels (INFO, WARN, ERROR,CRITICAL).
       - Maintain respective encrypted log groups with retention policy to 7 days
       - Use Metric Filter for keyword ERROR,  use this publish custom metric (e.g AppErrorCount)
       - Create Alarms for the metric [If AppErrorCount > 2 in 5 minutes], with SNS notification

**Aws cloudwatch log group**: 
Aws cloud watch log group is a logical collection of log streams that share the same retention, monitoring, and access control settings. Log groups are used to organize logs from different sources, such as applications or AWS services.we can create a log group in AWS Cloudwatch for our services and applications to store their logs. 
**Log levels**:
- **INFO**: General information about the application's operation.
- **WARN**: Indicates a potential issue that is not critical but should be monitored.
- **ERROR**: An error that has occurred, which may affect the application's functionality.
- **CRITICAL**: A severe error that may cause the application to crash or become unus

```mermaid
graph TD;
    A[Application Logs] -->|Log Levels| B[CloudWatch Log Group]
    B --> C[Encrypted Log Group with 7 Days Retention]
    C --> D[Metric Filter for ERROR Keyword]
    D --> E[Custom Metric: AppErrorCount]
    E --> F[Alarm: AppErrorCount > 2 in 5 minutes]
    F --> G[SNS Notification]
```
TO create a Log group in AWS cloudwatch by using terraform, we can use the following steps:
1. **Define the Log Group**: Use the `aws_cloudwatch_log_group` resource to create a log group.
```terraform

resource "aws_cloudwatch_log_group" "ecs_log_group" {
  name              = "/ecs/kushalsubedi"
  retention_in_days = 7

  tags = {
    Environment = "dev"
    Owner       = "kushalsubedi"
  }
}
```
2. **Configure Log Levels**: Ensure your application logs messages at the appropriate levels (INFO, WARN, ERROR, CRITICAL).
3. **Create Metric Filter**: Use the `aws_cloudwatch_log_metric_filter` resource to create a metric filter for the ERROR keyword. in our application we have `error` keywoard pattern so I'am using `error` keyword in metric filter.

```terraform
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
```
4. **Create Alarm**: Use the `aws_cloudwatch_metric_alarm` resource to create an alarm that triggers when the AppErrorCount exceeds 2 in 5 minutes.

```terraform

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
```    
In the above code, we have set 300 second as period which is equivalent to 5 minutes, and the threshold is set to 2. This means that if the AppErrorCount exceeds 2 within a 5-minute period, the alarm will be triggered.

5. **Create SNS Topic**: Sns topics are used to send notifications when the alarm is triggered. Use the `aws_sns_topic` resource to create an SNS topic.

```terraform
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
```
In the above code, we have created an SNS topic named `app-alerts` and subscribed to it with an email endpoint. The SNS topic policy allows CloudWatch to publish messages to the topic. and we have also attached policy to the SNS topic to allow CloudWatch to publish messages to it.

After applying the above terraform code, we will have a CloudWatch log group with the specified retention policy, a metric filter for ERROR logs, an alarm that triggers when the error count exceeds 2 in 5 minutes, and an SNS topic to send notifications.


![alt text](materials/image.png)
**Application specific log streams**:
![alt text](materials/image-1.png)

### 2. accept the SNS subscription in your email.
![alt text](materials/image-2.png)

To simulate an error , hit not registered endpoints in your API after hitting the unregistered endpoints we can get SNS notification in our email.
![alt text](materials/image-3.png)


## Create a Lambda Function with trigger as SNS (from above) and forward message to the Slack Channel.
Lambda functions are serverless compute, we can use lambda functions to process events from sns topic.

```mermaid
graph TD;
    A[SNS Topic] -->|Trigger| B[Lambda Function]
    B --> C[Slack Channel,message]
```
lambda function to forward SNS messages to Slack channel can be created using the following steps:
1. **Create a Lambda Function**: Use the `aws_lambda_function` resource to create a Lambda function that will be triggered by the SNS topic.
```dotnetcli
resource "aws_lambda_function" "sns_to_slack" {
  filename         = "${path.module}/notification.zip"
  function_name    = "kushal-sns-to-slack"
  role             = aws_iam_role.lambda_sns_slack_role.arn
  handler          = "lambda_function.lambda_handler"
  runtime          = "python3.12"
  source_code_hash = filebase64sha256("${path.module}/notification.zip")

  environment {
    variables = {
      SLACK_WEBHOOK_URL = "https://hooks.slack.com/services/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"
    }
  }

  depends_on = [aws_iam_role_policy_attachment.lambda_logs_policy]
}
```

1. **Set Up Permissions**:
   Ensure the Lambda function has permissions to read from the SNS topic and send messages to Slack.
```dotnetcli
resource "aws_iam_role" "lambda_sns_slack_role" {
  name = "lambda_sns_slack_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Effect = "Allow",
      Principal = {
        Service = "lambda.amazonaws.com"
      },
      Action = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "lambda_logs_policy" {
  role       = aws_iam_role.lambda_sns_slack_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}
resource "aws_sns_topic_subscription" "slack_lambda_subscription" {
  topic_arn = aws_sns_topic.app_alerts.arn
  protocol  = "lambda"
  endpoint  = aws_lambda_function.sns_to_slack.arn
}
resource "aws_lambda_permission" "allow_sns_invoke" {
  statement_id  = "AllowExecutionFromSNS"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.sns_to_slack.function_name
  principal     = "sns.amazonaws.com"
  source_arn    = aws_sns_topic.app_alerts.arn
}
```



3. **Write function of slack webhook**: The Lambda function should parse the SNS message and send it to the Slack channel using a webhook URL.

4. **Configure the SNS Trigger**: Use the `aws_lambda_permission` resource to allow the SNS topic to invoke the Lambda function.
 
5. **Deploy the Lambda Function**: Use the `aws_lambda_function` resource to deploy the function with the necessary environment variables, such as the Slack webhook URL.

Write a lambda function in Python to forward SNS messages to Slack:

Before deploying we need slacck webhook URL, So we need to create a Slack Channel and set up and Incoming Webhook in slack.
[Follow the link to create a channel and webhok](https://48-batchfellowship.slack.com/services/9288262577264?updated=1)

```python
import json
import urllib3

APP_NAME = " *Kushal ECS App*"
ALERT_ICON = "🚨"
FOOTER_ICON = "🧾"
INFO_ICON = "💡"


def lambda_handler(event, context):
    webhook_url = "https://hooks.slack.com/services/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"
    http = urllib3.PoolManager()

    for record in event["Records"]:
        message = record["Sns"]["Message"]
        subject = record["Sns"].get("Subject", "SNS Alert")

        slack_message = {
            "text": f"{ALERT_ICON} *ALERT TRIGGERED!*",
            "blocks": [
                {
                    "type": "section",
                    "text": {"type": "mrkdwn", "text": f"{ALERT_ICON} *{subject}*"},
                },
                {
                    "type": "context",
                    "elements": [
                        {
                            "type": "mrkdwn",
                            "text": f"{INFO_ICON} {APP_NAME} has triggered an alert.\n\n*Details:*",
                        }
                    ],
                },
                {
                    "type": "section",
                    "text": {"type": "mrkdwn", "text": f"```{message}```"},
                },
                {
                    "type": "context",
                    "elements": [
                        {
                            "type": "mrkdwn",
                            "text": f"{FOOTER_ICON} *SNS Source:* `{record['Sns']['TopicArn']}`",
                        }
                    ],
                },
            ],
        }

        encoded_payload = json.dumps(slack_message).encode("utf-8")
        response = http.request(
            "POST",
            webhook_url,
            body=encoded_payload,
            headers={"Content-Type": "application/json"},
        )
        print(f"Slack response: {response.status}")

    return {"statusCode": 200}
```
perform terraform apply


**Checking Lambda trigger from CLI**
![alt text](materials/image-4.png)

Application Error notifications 

##  Run 5 Log Insight Queries of your choice on the same log groups and attached screenshots as results

Queries are used to extract specific information from log data in AWS CloudWatch. Here are five example queries that can be run on the log group created earlier
### 1. Count of ERROR logs
```sql
fields @timestamp, @message
| filter @message like /(?i)error/
| stats count(*) as error_count by @message
| sort error_count desc
| limit 10
```
![alt text](materials/image-5.png)
### 2. Helps analyze response distribution if logs contain HTTP status codes (e.g., from Nginx or API Gateway).
```sql
fields @timestamp, @message
| filter @message like /HTTP\/\d+\.\d+/
| parse @message /HTTP\/(?<http_version>\d+\.\d+) (?<status_code>\d+)/
| stats count(*) as request_count by status_code
| sort request_count desc
| limit 10
```
![alt text](materials/image-6.png)

### 3. Getting info logs 
```sql
fields @timestamp, @message
| filter @message like 'info'
| sort @timestamp desc

```
![alt text](materials/image-7.png)

### 4. 404 notfound errors
```sql
fields @timestamp, @message
| filter @message like /404/
```
![alt text](materials/image-8.png)

### 5. Count bad gateway errors
```sql
fields @timestamp, @message
| filter @message like /502 Bad Gateway/
| stats count(*) as bad_gateway_count
| sort @timestamp desc
```
![alt text](materials/image-9.png)

## Codes can be found in [](/terraform/modules/logging/)