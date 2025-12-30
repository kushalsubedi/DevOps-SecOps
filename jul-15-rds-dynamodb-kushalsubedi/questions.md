1. Create a privately accessible RDS instance (small size) and use a Customer Managed Key (CMK) with KMS for encryption.
2. Connect the RDS instance to an EC2 instance, then attempt to connect locally and run the previously developed class application.
3. Use AWS Secrets Manager for credential management, and enable both password-based and IAM database authentication.
4. Create two users in the RDS instance (admin and readonly), and use these users to connect to the RDS.
5. Prepare a research and findings document on DynamoDB, including key concepts and best practices.
6. Create a DynamoDB table with on-demand capacity using partition keys and sort keys, then connect to it inside the VPC and access it from an EC2 instance.</br>
Note: Use Terraform to provision all the resources described above and also submit architecture diagram
