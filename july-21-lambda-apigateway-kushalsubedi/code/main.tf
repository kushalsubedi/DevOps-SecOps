terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

resource "aws_iam_role" "lambda_role" {
  name = "kushal-greeting-lambda-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "lambda_basic" {
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
  role       = aws_iam_role.lambda_role.name
}

resource "aws_lambda_function" "guest_greeting" {
  filename      = "guest_greeting.zip"
  function_name = "kushal-guest-greeting-function"
  role          = aws_iam_role.lambda_role.arn
  handler       = "index.lambda_handler"
  runtime       = "python3.9"

  source_code_hash = data.archive_file.guest_greeting_zip.output_base64sha256
}

data "archive_file" "guest_greeting_zip" {
  type        = "zip"
  output_path = "guest_greeting.zip"
  source {
    content  = <<EOF
import json

def lambda_handler(event, context):
    return {
        'statusCode': 200,
        'headers': {
            'Content-Type': 'application/json'
        },
        'body': json.dumps({'msg': 'Hello guest!'})
    }
EOF
    filename = "index.py"
  }
}

resource "aws_lambda_function" "dynamic_greeting" {
  filename      = "dynamic_greeting.zip"
  function_name = "kushal-dynamic-greeting-function"
  role          = aws_iam_role.lambda_role.arn
  handler       = "index.lambda_handler"
  runtime       = "python3.9"

  source_code_hash = data.archive_file.dynamic_greeting_zip.output_base64sha256
}

data "archive_file" "dynamic_greeting_zip" {
  type        = "zip"
  output_path = "dynamic_greeting.zip"
  source {
    content  = <<EOF
import json

def lambda_handler(event, context):
    # Extract the path parameter from the event
    path_parameters = event.get('pathParameters', {})
    dynamic_name = path_parameters.get('name', 'guest')
    
    return {
        'statusCode': 200,
        'headers': {
            'Content-Type': 'application/json'
        },
        'body': json.dumps({'msg': f'Hello {dynamic_name}!'})
    }
EOF
    filename = "index.py"
  }
}

resource "aws_api_gateway_rest_api" "greeting_api" {
  name        = "kushal-greeting-api"
  description = "API for greeting endpoints"

  endpoint_configuration {
    types = ["REGIONAL"]
  }
}

resource "aws_api_gateway_resource" "dynamic_resource" {
  rest_api_id = aws_api_gateway_rest_api.greeting_api.id
  parent_id   = aws_api_gateway_rest_api.greeting_api.root_resource_id
  path_part   = "{name}"
}

resource "aws_api_gateway_method" "root_get" {
  rest_api_id   = aws_api_gateway_rest_api.greeting_api.id
  resource_id   = aws_api_gateway_rest_api.greeting_api.root_resource_id
  http_method   = "GET"
  authorization = "NONE"
}

resource "aws_api_gateway_integration" "root_get_integration" {
  rest_api_id = aws_api_gateway_rest_api.greeting_api.id
  resource_id = aws_api_gateway_rest_api.greeting_api.root_resource_id
  http_method = aws_api_gateway_method.root_get.http_method

  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = aws_lambda_function.guest_greeting.invoke_arn
}

resource "aws_api_gateway_method" "dynamic_get" {
  rest_api_id   = aws_api_gateway_rest_api.greeting_api.id
  resource_id   = aws_api_gateway_resource.dynamic_resource.id
  http_method   = "GET"
  authorization = "NONE"
}

resource "aws_api_gateway_integration" "dynamic_get_integration" {
  rest_api_id = aws_api_gateway_rest_api.greeting_api.id
  resource_id = aws_api_gateway_resource.dynamic_resource.id
  http_method = aws_api_gateway_method.dynamic_get.http_method

  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = aws_lambda_function.dynamic_greeting.invoke_arn
}

resource "aws_api_gateway_deployment" "greeting_api_deployment" {
  depends_on = [
    aws_api_gateway_method.root_get,
    aws_api_gateway_method.dynamic_get,
    aws_api_gateway_integration.root_get_integration,
    aws_api_gateway_integration.dynamic_get_integration,
  ]

  rest_api_id = aws_api_gateway_rest_api.greeting_api.id
  stage_name  = "prod"
}

resource "aws_lambda_permission" "guest_lambda_permission" {
  statement_id  = "AllowExecutionFromAPIGateway"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.guest_greeting.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_api_gateway_rest_api.greeting_api.execution_arn}/*/GET/"
}

resource "aws_lambda_permission" "dynamic_lambda_permission" {
  statement_id  = "AllowExecutionFromAPIGateway"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.dynamic_greeting.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_api_gateway_rest_api.greeting_api.execution_arn}/*/GET/*"
}

output "api_endpoint" {
  description = "API Gateway endpoint URL"
  value       = aws_api_gateway_deployment.greeting_api_deployment.invoke_url
}

output "guest_endpoint" {
  description = "Endpoint for guest greeting"
  value       = "${aws_api_gateway_deployment.greeting_api_deployment.invoke_url}/"
}

output "dynamic_endpoint_example" {
  description = "Example endpoint for dynamic greeting"
  value       = "${aws_api_gateway_deployment.greeting_api_deployment.invoke_url}/intern"
}

output "test_commands" {
  description = "Test commands using curl"
  value       = <<EOF
# Test guest endpoint:
curl ${aws_api_gateway_deployment.greeting_api_deployment.invoke_url}/

# Test dynamic endpoint with 'intern':
curl ${aws_api_gateway_deployment.greeting_api_deployment.invoke_url}/intern

# Test with any other name:
curl ${aws_api_gateway_deployment.greeting_api_deployment.invoke_url}/developer
EOF
}
