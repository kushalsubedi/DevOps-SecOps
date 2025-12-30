provider "aws" {
  region = "us-east-1"
}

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
