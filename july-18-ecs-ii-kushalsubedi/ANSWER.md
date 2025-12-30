### What is ECR ?
ECR is a Aws `Docker Hub` equivakent. It is a fully managed docker container, it is used to store and manage Docker ./materials/images. 
**Features of ECR:**
- Fully managed by AWS.
- Integrated with AWS services like ECS, EKS, and Lambda.
- Provides high availability and durability.
- Manages the lifecycle of ./materials/images.
- Supports private repositories.
- Can be encrypt with KMS. 
- Supports ./materials/image scanning for vulnerabilities.
## Q1
### Creating a ECR `Repository` 
To create a new ECR repository. Follow the steps below:
- GO to ECR console and create a new repository.
- Provide a name for the repository.
![alt text](./materials/image.png)
- Encrypt your repository with KMS, I have used my previous class key.
![alt text](./materials/image-1.png)
- To enable Scan on push, switch the toggle to `ON`.
- ![alt text](./materials/image-2.png) 
- Click on `Create` button.
![alt text](./materials/image-3.png)
### Now to push ./materials/image to ECR follow given steps:
- Open your Favourite terminal and run docker login command for ECR. we can get the command in the created repository.
- ![alt text](./materials/image-4.png)
TO Retrive the token and login to ECR, run the following command:
```bash
aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin 702865854817.dkr.ecr.us-east-1.amazonaws.com
```
![alt text](./materials/image-5.png)
- Now tag your ./materials/image with the ECR repository URI.
- I have ./materials/images already so i'll retag my ./materials/image with the ECR repository URI.
![alt text](./materials/image-6.png)
```bash 
docker tag kushalsubedi/frontend:v3.0.0 702865854817.dkr.ecr.us-east-1.amazonaws.com/kushalsubedi/frontend:latest
```
![alt text](./materials/image-7.png)
- Push the ./materials/image to ECR.
```bash
docker push 702865854817.dkr.ecr.us-east-1.amazonaws.com/kushalsubedi/frontend:latest 
```
![alt text](./materials/image-8.png)
NOw we can see our ./materials/image is available in the ECR repository.
![alt text](./materials/image-9.png)
- We can also see the ./materials/image scan result in ./materials/image detail page.
![alt text](./materials/image-10.png)

Similarly push backend ./materials/image to ECR.
![alt text](./materials/image-11.png)

### configure Life Cycle policy to delete untagged ECR ./materials/images older than 1 month.

- Go to the ECR repository and click on `Lifecycle Policy`.
- Click on `Edit` button.

![alt text](./materials/image-12.png)
- Click on `Save` button.

## Q2. Deploy your frontend application and backend application in ECS using EC2 launch type
- Use ./materials/images from ECR
- Network Mode: awsvpc
- Use Service Connect to connect your frontend to backend
- Browse your Frontend with endpoint frontend.<yourname>.devsec………….
- (should direct http to https)
---

To Deploy Frontend and backend application in ECS using EC2 launch type, follow the steps below:
- go to cloud map and create a new namespace.
- Add following details:
- ![alt text](./materials/image-13.png)

### Create a new backend task definition.
- Go to ECS console and create a new task definition.
- Select `EC2` launch type.
![alt text](./materials/image-14.png)
- Create container defination for backend.
![alt text](./materials/image-15.png)
### define a service with service connect.
- Go to ECS console and create a new service in your cluster.
- Select `EC2` launch type.
![alt text](./materials/image-16.png)
- Select the namespace you created earlier.
![alt text](./materials/image-17.png)
- check on client and server side service connect.
![alt text](./materials/image-18.png)
- Add port and dns name.
![alt text](./materials/image-19.png)

### Create Frontend task definition.
![alt text](./materials/image-20.png)
- add container defination for frontend.
![alt text](./materials/image-21.png)
- Add backend url in environment variable.
![](./materials/image-22.png)
- Add frontend service connect.
![alt text](./materials/image-23.png)
- only include client side service connect.

### Create Namespace 
Namespace is used to group services in service connect.
- Go to cloud map and create a new namespace.
- select Api and Dns query over vpc.

![alt text](./materials/image-32.png)
![alt text](./materials/image-33.png)



### Create Application Load Balancer.
- Go to EC2 console and create a new Application Load Balancer.
- Select Application Load Balancer`.
![alt text](./materials/image-24.png)
**Create a Listener for port 80**
- Write a rule for port 80 http redirect

![alt text](./materials/image-25.png)
![alt text](./materials/image-26.png)

**Create A target group for frontend**
- Go to EC2 console and create a new target group.
- Select `IP` as target type.
![alt text](./materials/image-27.png)
- Don't forget to select your group vpc 
![alt text](./materials/image-28.png)
- Add health check path as `/`
![alt text](./materials/image-29.png)
![alt text](./materials/image-30.png)

### Update Frontend service to use ALB.
- Go to ECS console and update your frontend service.
![alt text](./materials/image-31.png)

### Use previously created Namespace.
In your frontend service defination, use the previously created namespace.
![alt text](./materials/image-34.png)

### Access your frontend application.
- Go to the ALB and copy the DNS name.
- Open your browser and paste the DNS name.
![alt text](./materials/image-35.png)
YOu can see following page in your Brouser.
![alt text](./materials/image-36.png)

## Add A record in Route 53.
- Go to Route 53 and head to your hosted zone.
- Create a new record set.
- Select `A - IPv4 address` as record type.
![alt text](./materials/image-37.png)
![alt text](./materials/image-38.png)

### Access your frontend application with custom domain.
- Open your browser and paste the custom domain.
![alt text](./materials/image-39.png)

### To enable Https Follow the given steps:
- Go to your ALB and create a new listener for port 443.
- Select `HTTPS` as protocol.
![alt text](./materials/image-42.png)
- Update it to your Target group 
![alt text](./materials/image-43.png)
![alt text](./materials/image-41.png)
- Select your certificate.
![alt text](./materials/image-44.png)
## update your HTTP 80 listener to redirect to HTTPS.
![alt text](./materials/image-45.png)
**getting HTTPS response**
NOw reload your tab in browser and you should see the HTTPS response.
![alt text](./materials/image-46.png)
![alt text](./materials/image-47.png)
**getting backend response in network tab**

![alt text](./materials/image-40.png)

we are getting 200 ok while hitting the backend api.

## Q3. Deploy your frontend application and backend application in ECS using Fargate launch type

![alt text](materials/image500.png)

We have to deploy our frontend application using cloudfront + s3 and our backend in ECS Cluster using Fraget launch type. While our Database is on the RDs we will use it , we have pushed our image  to ECR in previous steps. we will use the same image to deploy our backend. 

**STEPS TO DEPLOY BACKEND APPLICATION IN ECS**
### 1. Create a ALB for backend application.
To create a new ALB for backend application, Follow the terraform code
```hcl
resource "aws_lb" "alb" {
  name                       = "${var.kushal_user}-alb"
  internal                   = false
  load_balancer_type         = "application"
  security_groups            = [aws_security_group.ecs_sg.id]
  subnets                    = var.public_subnet_ids
  enable_deletion_protection = false
}
``` 
- I have added security group and allowed port 80,443, 3000 and 3001 in the security group of ALB 
- I have used public subnets for the ALB.
- I have used `application` load balancer type.
- Target group is created for the ALB to route the traffic to the backend service.

Whole code for ALB is present in **[ALB-CODE](./terraform/modules/alb/)**

### 2. Create ECS cluster, service and task definition for backend application 
Now we need to run our bacend application in ECS cluster using Farget launch type. to do so i have created a module for ECS Cluster, service and task definition In that module.

```hcl

resource "aws_ecs_cluster" "ecs_cluster" {
  name = var.cluster_name
  # cluster = aws_ecs_cluster.ecs_cluster.id

}

resource "aws_ecs_task_definition" "this" {
  family                   = var.task_family
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = var.task_cpu
  memory                   = var.task_memory
  execution_role_arn       = var.execution_role_arn
  task_role_arn            = var.task_role_arn
  container_definitions    = jsonencode(var.container_definitions)
}

resource "aws_ecs_service" "this" {
  name            = var.service_name
  cluster         = aws_ecs_cluster.ecs_cluster.id
  task_definition = aws_ecs_task_definition.this.arn
  launch_type     = "FARGATE"
  desired_count   = var.desired_count

  enable_execute_command = true

  network_configuration {
    subnets          = var.subnet_ids
    security_groups  = var.security_group_ids
    assign_public_ip = true
  }


``` 
**NOTE**: Make sure to add public ip in network configuration , so that the application will be able to pull the image from ECR. without doing so, it will not be able to pull the image from ECR. 

In the above code i have used load balancer to route traffic to backend 

```terraform
  dynamic "load_balancer" {
    for_each = var.load_balancers
    content {
      target_group_arn = load_balancer.value.target_group_arn
      container_name   = load_balancer.value.container_name
      container_port   = load_balancer.value.container_port
    }
  }

  depends_on = [aws_ecs_task_definition.this]
}

```
full code for ECS Cluster, service and task definition is present in **[ECS-CODE](./terraform/modules/ecs/)**

### 3. Create a RDS instance for backend application
I have utilized my previous assignment RDS module to create a RDS instance for backend application. Code is present in **[RDS-CODE](./terraform/modules/rds/)**
Rds will be responsible for storing blogs data and user data of the backend applications that we are using. 

**Checking RDS connection in our ECS instances**
Use aws exec command to connect to the ECS instance and check the RDS connection.
![alt text](/materials/image501.png)

our ECS container can connect to RDS, now check the migrations if they are applied or not. 
![alt text](/materials/image502.png)

Our migration are already applied, so we can use the RDS instance in our backend application.
### 4. We need to host our backend application by using host based routing in ALB.
TO hosr our backend application we need to create route 53 record set for the ALB, so that we can access our backend application using custom domains endpoint. To achieve this i have created a module for Route 53 record set. Code is present in **[ROUTE53-CODE](./terraform/modules/route53/)**

```hcl
resource "aws_route53_record" "backend1" {
  zone_id = var.zone_id
  name    = "backend1.${var.domain}"
  type    = "A"

  alias {
    name                   = var.alb_dns_name
    zone_id                = var.alb_zone_id
    evaluate_target_health = true
  }
}

resource "aws_route53_record" "backend2" {
  zone_id = var.zone_id
  name    = "backend2.${var.domain}"
  type    = "A"

  alias {
    name                   = var.alb_dns_name
    zone_id                = var.alb_zone_id
    evaluate_target_health = true
  }
}
```
Accessing our backend applications using custom domain.
![alt text](/materials/image503.png)
![alt text](/materials/image504.png)

We can see that our backend applications are accessible using custom domain.

### 5. Create a listener rule for ALB to route traffic to backend service.
after creating the record we need to set the target group in the ALB to route the traffic to the backend service. I have used priority record to route the traffic to the backend service.
 
```hcl
resource "aws_lb_listener_rule" "backend1_rule" {
  listener_arn = aws_lb_listener.https.arn
  priority     = 10

  condition {
    host_header {
      values = ["backend1.${var.domain}"]
    }
  }

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.tg_backend1.arn
  }
}

resource "aws_lb_listener_rule" "backend2_rule" {
  listener_arn = aws_lb_listener.https.arn
  priority     = 20

  condition {
    host_header {
      values = ["backend2.${var.domain}"]
    }
  }

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.tg_backend2.arn
  }
}
```
The priority will be responsible for routing to either backend1 or backend2 target group. since we have routed both backend service in port  443, we need to set the priority to route the traffic to the correct target group.

### 5. Create a S3 bucket for frontend application. 
S3 bucket will be used to host the frontend application. together with Cloudfront so that we can access the frontend application using custom domain. 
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
  name                              = "kushal-${var.bucket_name}"
  description                       = "kushal for ${var.bucket_name}"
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
    # origin_path              = "/dist"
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
  custom_error_response {
    error_code         = 403
    response_code      = 200
    response_page_path = "/index.html"
  }

  custom_error_response {
    error_code         = 404
    response_code      = 200
    response_page_path = "/index.html"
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



data "aws_route53_zone" "main" {
  name         = var.custom_domain
  private_zone = false
}
resource "aws_route53_record" "alias" {
  zone_id = data.aws_route53_zone.main.zone_id
  name    = var.custom_domain
  type    = "A"

  alias {
    name                   = aws_cloudfront_distribution.cdn.domain_name
    zone_id                = aws_cloudfront_distribution.cdn.hosted_zone_id
    evaluate_target_health = false
  }
}


resource "aws_s3_bucket_policy" "frontend_policy" {
  bucket = aws_s3_bucket.frontend.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "cloudfront.amazonaws.com"
        }
        Action   = "s3:GetObject"
        Resource = "${aws_s3_bucket.frontend.arn}/*"
      }
    ]
  })
}

```
**NOTE 1** : We need to redirect all error codes to index.html file, so that the frontend application can handle the routing. without doing so, the s3 bucket will not be able to serve the routes that were not defined in the s3 bucket. so redirecting all error codes to index.html file will help us to handle the routing in the frontend application.

**NOTE 2**: We need to create a cloudfront distribution to serve the frontend application, so that we can access the frontend application using custom domain.


### 6. Now we need to define our module in the main file.
**[MAIN.TF](./terraform/main.tf)**
**Copy our dist folder to the s3 bucket**
```bash
aws s3 copy --recursive ./dist/ s3://kushal-frontend-static-site
```    

### 7. Checking the frontend application in the browser.
After applying the terraform code, we can see that our frontend application is hosted in the S3 bucket and served by the Cloudfront distribution.
**s3 bucket**
![alt text](materials/image505.png)

**Website endpoint**
![alt text](materials/image506.png)

### Architecture Diagram
![alt text](materials/archi.png)