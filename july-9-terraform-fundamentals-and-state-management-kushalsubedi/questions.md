#### Initialize Terraform Project:
- Create a new Terraform project.
- Configure the AWS provider using your credentials.

#### Create Resources in AWS:
Provision:
- 1 S3 bucket with versioning enabled.
- 1 EC2 instance (t2.micro, Amazon Linux).

Add Cloudflare Provider or Route53 resource (Optional for those with a domain):
- Create a DNS A record that points to the EC2 instance IP.

Configure Remote State:
- Store Terraform state in an S3 bucket.
- Enable locking using a DynamoDB table or Only S3.

#### Deliverables:
GitHub repo containing:
- Terraform config files
- backend.tf for remote state

Bonus (Optional):
- Use terraform import to import an existing AWS resource into state.
