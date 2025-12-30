## Q1. Create a lambda function to print the sum of numbers passed in the event.<br/>
AC-1: When I pass the following json object in event<br/>
{“numbers” : [1,2,3]}, the lambda function should return 6.

### What is lambda_handler ?
lambda_handler is the entry point for the AWS Lambda function. It is the function that AWS Lambda calls to start execution of your code.
### lambda function
lambda_handler is a function that takes two parameters: event and context. The event parameter contains the input data for the function, while the context parameter provides information about the execution environment.

## Steps to create the lambda function:
1. Create a new Lambda function in the AWS Management Console.
2. Choose the runtime (e.g., Python, Node.js).
3. Write the lambda_handler function to compute the sum of numbers passed in the event.
![alt text](./materials/image.png)
4. Select your vpc and security group.
![alt text](./materials/image-1.png)
5. And create the function.
![alt text](./materials/image-2.png)
6. Writing the function 
![alt text](./materials/image-3.png)
### Writing the lambda_handler function in js 
```javascript
export async function handler(event) {
    const numbers = event.numbers || [];
    const total = numbers.reduce((acc, num) => acc + num, 0);
    return total;
}

```
7. Deploy the function.
![alt text](./materials/image-4.png)

8. Write test Case 
![alt text](./materials/image-5.png)

9. Run the test case using invoke button.
![alt text](./materials/image-6.png)


## Q3. Create lambda functions which returns 200 OK response as {“msg”: “Hello fellow!”} and Expose the lambda function URL.

To expose a Lambda function URL, you can follow these steps:
1. **Create a Lambda Function**: In the AWS Management Console, create a new Lambda
2 **GO to Function URL**: After creating the Lambda function, navigate to the "Configuration" tab.
3. **Enable Function URL**: Under the "Function URL" section, click on "Create function URL".
4. **Configure URL Settings**: You can set the authentication type (e.g., AWS_IAM, NONE) and other settings as needed.
![alt text](./materials/image-8.png)
![alt text](./materials/image-7.png)
5. **Deploy the Function**: After configuring the function URL, deploy the Lambda function.
![alt text](./materials/image-9.png)


## Q4. Create a lambda function which returns 200 OK response as {“msg”: “Hello fellow!”} and Expose the lambda function URL with API Gateway.

TO create a Lambda function that returns a 200 OK response with a message and expose it via API Gateway, follow these steps

1. Define your terraform code in main.tf file as follows

2. Add Role for Lambda function and attach it 
```hcl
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
```
3. As suggested in the question create a Lambda function that returns a 200 OK response with a message Hello guest
```hcl
resource "aws_lambda_function" "guest_greeting" {
  filename      = "guest_greeting.zip"
  function_name = "kushal_guest_greeting_function"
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
```
I have used python3.9 as runtime and used python code as im previously familier with python. The `node.js` code was causing error while hitting the endpoint.

4. Similarly add a Lambda function that returns a 200 OK response with a message Hello `{}` dynamically based on the path parameter
```hcl
esource "aws_lambda_function" "dynamic_greeting" {
  filename      = "dynamic_greeting.zip"
  function_name = "kushal_dynamic_greeting_function"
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
```
In above 2 Code block i have add code in the lambda handeler to return the desire response as per the question. i have zipped the code and added it to the lambda function using `data "archive_file"` block. we need it because we need to transform code and upload it to the lambda function.

## Create API Gateway to expose the Lambda function URL 
```hcl
resource "aws_api_gateway_rest_api" "greeting_api" {
  name        = "kushal-greeting-api"
  description = "API for greeting endpoints"

  endpoint_configuration {
    types = ["REGIONAL"]
  }
}
```
** Now we need to add the route for the Lambda function URL. We will create a resource for the root path (/) and another for the dynamic path (/name)**
```hcl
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
```

We have defined dynamic resource for the path parameter `{name}` and added a GET method for the root path `/`, and a root_get method for the root path `/` with no authorization.
It is because we have requiremet of returninf 200 OK response as {“msg”: “Hello guest!”} and another lambda function should return 200 OK response with {“msg” : “Hello {dynamicRouteName}!” and expose it with API Gateway. 

**Now we need to link the Lambda function to the API Gateway method**
```hcl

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
```
In the above code, we have linked the `guest_greeting` Lambda function to the root path `/` and the `dynamic_greeting` Lambda function to the dynamic path `/{name}` and set the integration type to `AWS_PROXY` to allow direct invocation of the Lambda function. it is because `AWS_PROXY` integration allows the API Gateway to pass the entire request to the Lambda function, which is useful for handling dynamic paths and parameters.


## now we need to deploy the API gateway to make it accessible 
```hcl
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

``` 
I have update the `aws_api_gateway_deployment` resource to include the dependencies on the methods and integrations we created. This ensures that the API Gateway is deployed after the creation of the methods and integrations.

NOw we need to give permission to the API Gateway to invoke the Lambda functions
```hcl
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
``` 
This code block grants the necessary permissions for the API Gateway to invoke the Lambda functions. The `source_arn` specifies the API Gateway execution ARN, allowing it to call the Lambda functions. Cause we have used `AWS_PROXY` integration, we need to give permission to the API Gateway to invoke the Lambda functions.

Scenario after applying the code. 
**in terminal** 
![alt text](./materials/image-10.png)

## IN Aws Console 
![alt text](./materials/image-12.png)
![alt text](./materials/image-13.png)
![alt text](./materials/image-14.png)
We can see the route in API gateway now we can test the endpoints using that route.
![alt text](./materials/image-15.png)

Testing with intern route
![alt text](./materials/image-16.png)
**Testing with username**
![alt text](./materials/image-17.png)

![alt text](./materials/image-18.png)
![alt text](./materials/image-19.png)




### Compressing file 

Using Aws lambda to compress files that were added into s3 bucket `/uncompressed/` and save it to `/compressed/` directory.
To acheive this we need to write a terraform file to provision lamda and s3 bucket and we need to add a lambda function to compress the file and save it to the `/compressed/` directory.
```hcl
resource "aws_s3_bucket" "jpeg_bucket" {
  bucket = "jpeg-compressor-kushal"

  tags = {
    Name    = "jpeg-compressor-kushal"
    Creator = "kushalsubedi"
  }
}

resource "aws_iam_role" "lambda_role" {
  name = "jpeg-compressor-kushal"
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
```
The above code block creates an S3 bucket named `jpeg-compressor-kushal` and an IAM role for the Lambda function with the necessary permissions to access the S3 bucket. 

Add get and put permissions to the S3 bucket for the Lambda function
```hcl
resource "aws_iam_policy" "lambda_s3_policy" {
  name = "jpeg-compressor-s3-kushal"
  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect = "Allow",
        Action = [
          "s3:GetObject",
          "s3:PutObject"
        ],
        Resource = "${aws_s3_bucket.jpeg_bucket.arn}/*"
      }
    ]
  })
}
resource "aws_iam_role_policy_attachment" "lambda_basic" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_iam_role_policy_attachment" "lambda_s3_attach" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = aws_iam_policy.lambda_s3_policy.arn
}

```
Create a Lambda function for compressing the JPEG files
```hcl
resource "aws_lambda_function" "jpeg_compressor" {
  function_name    = "jpeg-compressor-kushal"
  role             = aws_iam_role.lambda_role.arn
  handler          = "compressor_jpeg.lambda_handler"
  runtime          = "python3.12"
  filename         = "${path.module}/compress_jpeg.zip" 
  source_code_hash = filebase64sha256("${path.module}/compress_jpeg.zip")

  environment {
    variables = {
      BUCKET = aws_s3_bucket.jpeg_bucket.bucket
    }
  }

  depends_on = [
    aws_iam_role_policy_attachment.lambda_basic,
    aws_iam_role_policy_attachment.lambda_s3_attach
  ]
}
```
I have used python provider to write the lambda function to compress the JPEG files. The `compress_jpeg.zip` file should contain the Python code for the Lambda function, which will handle the compression logic.

update the Lambda function to allow S3 to trigger it
```hcl
resource "aws_lambda_permission" "allow_s3" {
  statement_id  = "AllowS3Invoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.jpeg_compressor.function_name
  principal     = "s3.amazonaws.com"
  source_arn    = aws_s3_bucket.jpeg_bucket.arn
}

resource "aws_s3_bucket_notification" "notify_lambda" {
  bucket = aws_s3_bucket.jpeg_bucket.id

  lambda_function {
    lambda_function_arn = aws_lambda_function.jpeg_compressor.arn
    events              = ["s3:ObjectCreated:*"]
    filter_prefix       = "uncompressed/"
    filter_suffix       = ".jpeg"
  }

  depends_on = [aws_lambda_permission.allow_s3]
}
```
This code block sets up the S3 bucket notification to trigger the Lambda function whenever a new JPEG file is uploaded to the `/uncompressed/` directory. The Lambda function will then compress the file and save it to the `/compressed/` directory.

python code using pillow library to compress the JPEG files
```python
import boto3
import os
from PIL import ./materials/image
import io

s3 = boto3.client("s3")


def lambda_handler(event, context):
    for record in event["Records"]:
        bucket = record["s3"]["bucket"]["name"]
        key = record["s3"]["object"]["key"]

        if not key.endswith(".jpeg") or not key.startswith("uncompressed/"):
            print("Not a JPEG or not in the uncompressed/ folder. Skipping.")
            return

        obj = s3.get_object(Bucket=bucket, Key=key)
        ./materials/image_content = obj["Body"].read()

        ./materials/image = ./materials/image.open(io.BytesIO(./materials/image_content))
        buffer = io.BytesIO()
        ./materials/image.save(buffer, "JPEG", optimize=True, quality=70)
        buffer.seek(0)

        compressed_key = key.replace("uncompressed/", "compressed/", 1)
        s3.put_object(
            Bucket=bucket, Key=compressed_key, Body=buffer, ContentType="./materials/image/jpeg"
        )

        print(f"Compressed ./materials/image saved to {compressed_key}")
```
Now we need to zip the python code along the pip `Pillow` package and upload it to the `compress_jpeg.zip` file. 
```bash
pip install Pillow -t .
zip -r compress_jpeg.zip .
```
and apply the terraform code to create the resources
```bash
terraform init
terraform apply
```
After applying the terraform code we can see the lambda is provisioned 
![alt text](./materials/image-20.png)


We Can also see that our codespace have required packages and the code 
![alt text](./materials/image-24.png)
**S3 bucket** 
![alt text](./materials/image-21.png)
We can see we have uncompressed and compressed directories in the S3 bucket. 
Now we can upload a JPEG file to the `/uncompressed/` directory and the Lambda function will automatically compress it and save it to the `/compressed/` directory.
![alt text](./materials/image-22.png)
these are the files that are uploaded to the `/uncompressed/` directory.
now we can see the compressed files in the `/compressed/` directory
![alt text](./materials/image-23.png)

![alt text](./materials/image222.png)