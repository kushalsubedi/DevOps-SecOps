[![Review Assignment Due Date](https://classroom.github.com/assets/deadline-readme-button-22041afd0340ce965d47ae6ef1cefeee28c7c493a6346c4f15d667ab976d596c.svg)](https://classroom.github.com/a/OYajHo4x)
### 1.
- Create ECR
- ECR must be encrypted with your own KMS Key.
- Upload your Docker image(frontend,backend).
- Show the image scanned result.
- Also configure Life Cycle policy to delete untagged ECR Images older than 1 month.

### 2. 
- Deploy your frontend application and backend application in ECS using EC2 launch type
- Use Images from ECR
- Network Mode: awsvpc
- Use Service Connect to connect your frontend to backend 
- Browse your Frontend with endpoint frontend.<yourname>.devsec………….
- (should direct http to https)

### 3. Using Terraform
- FE: S3 + Cloudfront (URL: frontend.<yourname>.devsec………….)
- BE: Deploy ECS Fargate using task definition, ECS Service, ALB(Public Subnets) (URL: backend.<yourname>.devsec………….)
- DB: RDS
- Show your application browsing via Route53 (frontend, backends)

## Bonus: 
- For Q3. Deploy your BE in private subnet, ECS Fargate using task definition, ECS Service, ALB(Private Subnets) (URL: backend.<yourname>.devsec………….)
