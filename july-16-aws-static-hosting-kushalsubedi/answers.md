## Q1. Create sub domain(your-name.devsecops.prajeshpradhan.com.np)
   - Create a wildcard ACM for your sub-domain

To create subdomain `kushalsubedi.devsecops.prajeshpradhan.com.np`, follow these steps:
- GO to ACM in AWS Management Console.
![alt text](./materials/request.png)
- Request a public certificate.
- Enter the domain name as `kushalsubedi.devsecops.prajeshpradhan.com.np `  and also add a wildcard entry `*.kushalsubedi.devsecops.prajeshpradhan.com.np`.
 ![alt text](./materials/2.png)
Click on  Create record in Route 53.
- after clicking you should see the following screen.
![alt text](./materials/3.png)
- Click on Create records in Route 53. if already not created. or verified.
- After creating record your domain and wildcard entry should be in the status of `Issued`. it might take some time to get issued. normally it takes 5-10 minutes.

## Q2. Create s3 with versioning enabled to host the front end application but with s3 Static website hosting.
![alt text](./materials/s31.png)
- Go to S3 in AWS Management Console.
- Click on Create bucket.
- Enter the bucket name as `kushalsubedi.devsecops.prajeshpradhan.com.np`.
- Disable Block all public access.
- Enable versioning.
- Click on Create bucket.
![alt text](./materials/s32.png)
- After creating the bucket, add index.html file to the bucket.
- Go to Properties tab of the bucket.
- Scroll down to Static website hosting.
- Enable Static website hosting.
- Enter index.html as the index document.
![alt text](./materials/s33.png)
- Click on Save changes.
Sometimes you might get an error saying `The bucket is not public`. In that case, you need to add a bucket policy to allow public access to the bucket.
- Go to Permissions tab of the bucket.
- Click on Bucket policy.
- Add the following policy:
```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "PublicReadGetObject",
      "Effect": "Allow",
      "Principal": "*",
        "Action": "s3:GetObject",    

        "Resource": "arn:aws:s3:::kushalsubedi.devsecops.prajeshpradhan.com.np/*"
    }
  ]
}
```
- Click on Save changes.
- Now your S3 bucket is ready to host the front end application.
- You can access the static website using the URL `http://kushalsubedi.devsecops.prajeshpradhan.com.np.s3-website-us-east-1.amazonaws.com/`.
![alt text](./materials/s34.png)

![alt text](./materials/s35.png)

## Q3. Using Terraform Modules:
### Create a S3 Bucket and AWS Cloudfront to host your front end application, do not make the s3 bucket public and enforce SSL

- Create a terraform directory and initialize it.
```bash
mkdir terraform
cd terraform
terraform init
```
- Create a file named `main.tf` in the terraform directory.
- Add the following code to the `main.tf` file:
- 
```hcl
module "frontend_static_site" {
  source        = "./modules/s3_cloudfront"
  region        = "us-east-1"
  bucket_name   = "kushal-frontend-static-site"
  custom_domain = "kushalsubedi.devsecops.prajeshpradhan.com.np"
  creator       = "kushalsubedi"
}
```
the above code will create a module named `frontend_static_site` which will create an S3 bucket and Cloudfront distribution to host the front end application.
- Create a directory named `modules` in the terraform directory.
```bash
mkdir modules
```
- Create a directory named `s3_cloudfront` in the `modules` directory.
```bash
mkdir -p modules/s3_cloudfront
```
- Create a file named `variables.tf` in the `modules/s3_cloudfront` directory.

- Add the following code to the `variables.tf` file

```terraform
variable "region" {
  default = "us-east-1"
}

variable "bucket_name" {
  default = "kushal-frontend-static-site"
}

variable "custom_domain" {
  default = "kushalsubedi.devsecops.prajeshpradhan.com.np"
}

variable "creator" {
  default = "kushalsubedi"
}

```
- Create a file named `main.tf` in the `modules/s3_cloudfront` directory.
- Add the following code to the `main.tf` file:

```hcl
provider "aws" {
  region = var.region
}

data "aws_acm_certificate" "cert" {
  domain      = var.custom_domain
  statuses    = ["ISSUED"]
  most_recent = true
}

resource "aws_s3_bucket" "frontend" {
  bucket = var.bucket_name

  tags = {
    Name    = var.bucket_name
    Creator = var.creator
  }
}

resource "aws_s3_bucket_public_access_block" "frontend" {
  bucket = aws_s3_bucket.frontend.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_cloudfront_origin_access_control" "oac" {
  name                              = "kushal-coac-${var.bucket_name}"
  description                       = "kushal-coac for ${var.bucket_name}"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

resource "aws_cloudfront_distribution" "cdn" {
  enabled             = true
  comment             = "CloudFront for ${var.bucket_name}"
  default_root_object = "index.html"
  price_class         = "PriceClass_100"

  origin {
    domain_name              = aws_s3_bucket.frontend.bucket_regional_domain_name
    origin_id                = aws_s3_bucket.frontend.id
    origin_access_control_id = aws_cloudfront_origin_access_control.oac.id
  }

  default_cache_behavior {
    allowed_methods  = ["GET", "HEAD"]
    cached_methods   = ["GET", "HEAD"]
    target_origin_id = aws_s3_bucket.frontend.id

    viewer_protocol_policy = "redirect-to-https"

    forwarded_values {
      query_string = false
      cookies {
        forward = "none"
      }
    }
  }

  viewer_certificate {
    acm_certificate_arn            = data.aws_acm_certificate.cert.arn
    ssl_support_method             = "sni-only"
    minimum_protocol_version       = "TLSv1.2_2021"
    cloudfront_default_certificate = false
  }

  aliases = [var.custom_domain]

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  tags = {
    Name    = var.bucket_name
    Creator = var.creator
  }
}

data "aws_iam_policy_document" "s3_policy" {
  statement {
    sid    = "AllowCloudFrontService"
    effect = "Allow"
    principals {
      type        = "Service"
      identifiers = ["cloudfront.amazonaws.com"]
    }

    actions   = ["s3:GetObject"]
    resources = ["${aws_s3_bucket.frontend.arn}/*"]
  }
}

resource "aws_s3_bucket_policy" "frontend" {
  bucket = aws_s3_bucket.frontend.id
  policy = data.aws_iam_policy_document.s3_policy.json
}

resource "null_resource" "upload_hello" {
  provisioner "local-exec" {
    command = <<EOT
      echo "Hello World" > index.html
      aws s3 cp index.html s3://${aws_s3_bucket.frontend.bucket}/index.html
    EOT
  }

  depends_on = [aws_s3_bucket.frontend]
}
```
this is our main code which will create an S3 bucket and Cloudfront distribution to host the front end application.

the each resource in the code does the following:
- `aws_s3_bucket`: Creates an S3 bucket with the specified name and tags.
- `aws_s3_bucket_public_access_block`: Blocks public access to the S3 bucket.
- `aws_cloudfront_origin_access_control`: Creates an origin access control for CloudFront to access the S3 bucket.
- `aws_cloudfront_distribution`: Creates a CloudFront distribution with the S3 bucket as the origin. It also sets up the viewer certificate using the ACM certificate for the custom domain.
- `aws_iam_policy_document`: Creates a policy document that allows CloudFront to access the S3 bucket.
- `aws_s3_bucket_policy`: Applies the policy document to the S3 bucket.
- `null_resource`: Uploads a simple `index.html` file to the S3 bucket.

After applying the above code, you will have an S3 bucket and CloudFront distribution set up to host your front end application. The S3 bucket will not be public, and SSL will be enforced through CloudFront.
## Aws Console of s3 bucket after applying the code:
![alt text](./materials/s3.png)

## Aws Console of CloudFront after applying the code:
![alt text](./materials/cloudfront.png)
## visit `kushalsubedi.devsecops.prajeshpradhan.com.np` to see the static website hosted on S3 and served through CloudFront.
![alt text](./materials/web2.png)


## Q4. Explain the advantages of using CloudFront with S3 have over using S3 alone for static content.


Both Amazon S3 and Amazon CloudFront are powerful services for hosting static content, but they serve different purposes and have distinct advantages when used together. Here are the key advantages of using CloudFront with S3 over using S3 alone for static content:

- CloudFront is a global CDN that caches content at edge locations around the world, reducing latency and improving load times for users regardless of their geographic location. S3 alone does not provide this global distribution.
 
- CloudFront can cache static content at edge locations, reducing the load on the S3 bucket and improving performance for end-users. This caching mechanism allows for faster content delivery and reduces the number of requests made to S3.

-  CloudFront provides built-in support for SSL/TLS, allowing you to serve your static content over HTTPS without additional configuration. 
- Caching is cheaper in cloudfront that helps in reducing the cost of serving data. 

- cloudfronts maps the domain name to the CloudFront distribution, allowing you to use a custom domain for your static content. This is not possible with S3 alone without additional configuration.

- cloudfront provides secure access to S3 resources by using origin access control (OAC) or origin access identity (OAI). 

- Cloudfront's logs are also present in the cloudfront console which helps in monitoring the traffic and performance of application. 

**S3 alone does not provide these features, making it less suitable for serving static content at scale**
## 5. How do Cloudfront Functions enhance the performance of website hosted on s3. Explain
CloudFront acts as a distributed network of servers strategically positioned around the world, reducing latency and improving load times by caching content closer to end-users. Paired with S3 Static Website Hosting, which provides reliable and cost-effective storage for static web content, this setup offers a robust platform for hosting and delivering websites, applications, and multimedia content.
![alt text](./materials/cs3.png)
Cloudfront Functions enhance the performance of websites by following ways:
- JavaScript functions executed at CloudFront edge locations

- Can modify requests and responses in real-time
- Ideal for lightweight tasks like URL rewrites, header manipulation, and response customization.

Some known use cases of Cloudfront Functions are:
**low latency** , **global coverage**, **cost-effective**, **customization**, **security**, and **scalability**.

## 6. Deploy frontend using AWS Amplify Hosting.

Aws Amplify is a relatively new service that provides a simple way to deploy and host web applications. It is a fully managed service that allows you to deploy your frontend application with just a few clicks.

To deploy your frontend application using AWS Amplify Hosting, follow these steps:
- Go to the AWS Amplify console.
![alt text](./materials/amplify.png)
- Click on "create app".
- Select "Host web app".
- Choose the repository where your frontend code is stored (e.g., GitHub, Bitbucket
GitLab, or AWS CodeCommit).
- Select a zip folder. (create dist from react app and zip it)
![alt text](./materials/zip.png)
- Click "save and deploy".
- Amplify will build and deploy your application.
- ![alt text](./materials/deploy.png)
**moment of truth**
![alt text](./materials/sedlyf.png)
due to quota full it failed to deploy the application
