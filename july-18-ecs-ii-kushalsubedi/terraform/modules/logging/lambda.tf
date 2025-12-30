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
