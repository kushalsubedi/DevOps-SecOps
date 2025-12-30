## Terraform 
Terraform is an infrastructure as code (IaC) tool that allows users to define and provision data center infrastructure using a declarative configuration language. It enables the automation of infrastructure management, making it easier to create, update, and version control cloud resources.

## Features of Terraform 


## Creating S3 Bucket 
To create a s3 bucket i created a s3 module first. 
![alt text](./materials/s3module.png)
Then i added main.tf file to the module with the following code:
![alt text](./materials/s3create.png)
I have used variables.tf file to define the variables used in the main.tf file
![alt text](./materials/s3var.png)



I have added s3 and ec2 modules to the root module
![alt text](./materials/main.png)
after adding all required modules and resources i ran terraform init to initialize the working directory containing the Terraform configuration files. This command downloads the necessary provider plugins and sets up the backend for state management.

![alt text](./materials/tfinit.png)
## terraform plan 
The `terraform plan` command is used to create an execution plan, showing what actions Terraform will take to change the current infrastructure to match the desired state defined in the configuration files
![alt text](./materials/tf-plan.png)

## after adding the EC2 instance
I created an EC2 module to create an EC2 instance. I added the following code to the main.tf file in the ec2 module
![alt text](./materials/ec2module.png)

Planning the EC2 instance creation
![alt text](./materials/planec2.png)

## Terraform Apply
Terraform apply is used to apply the changes required to reach the desired state of the configuration. It creates or updates the infrastructure as defined in the Terraform configuration files.

![alt text](./materials/apply-tf.png)

## Route 53 
I created a Route 53 module to create A record of my subdomain. I added the following code to the main.tf file in the route53 module
![alt text](./materials/route53code.png)
![alt text](./materials/route53.png)

## In my browser 
after i apply the route 53 changes i can access my subdomain in the browser
![alt text](./materials/browser.png)

## Applying s3 Backend 
To manage the Terraform state file in S3, I created a backend configuration in the main.tf file. This allows Terraform to store its state file in an S3 bucket,  I have also lock the file using s3 lock
![alt text](./materials/s3backend.png)

## Tfstate file in s3 

![alt text](./materials/file-ins3.png)
## Versioning the state file
To enable versioning for the state file in S3, I configured the S3 bucket to have versioning enabled. with following congiguration 
```hcl

resource "aws_s3_bucket_versioning" "versioning" {
  bucket = aws_s3_bucket.kushal_tf_bucket.id

  versioning_configuration {
    status = "Enabled"
  }
}
```
![alt text](./materials/versioned.png)

## Bucket in s3 
I have created another bucket in S3 and i want terraform to manage it so i added the exact bucket configuration code in the main.tf file in the s3 module. and then i ran `terraform import` command to import the existing bucket into Terraform state.
![alt text](./materials/consolebucket.png)

## Importing existing s3 bucket
To import the existing S3 bucket into Terraform state, I used the `terraform import` command. This command allows Terraform to recognize and manage resources that were created outside of Terraform.
```bash
 terraform import aws_s3_bucket.kushal-replicate-bucket kushal-replicate-bucket
```
![alt text](./materials/imports3.png)

## destroying the resources 
After completing the project, I decided to destroy all the resources created by Terraform. The `terraform destroy` command is used to remove all the resources defined in the Terraform configuration files. This command prompts for confirmation before proceeding with the destruction of resources.
![alt text](./materials/destroy.png)
![alt text](./materials/destroy2.png)

While destroying i wasnot able to delete s3 buckets because those aren't empty.one of them had my tf state file so i remove the bucket manually.

## deleting the state file bucket manually 
![alt text](./materials/manually.png)

## I THIS DIRECTORY I HAVE MY TERRAFORM [CODE](./terraform/)