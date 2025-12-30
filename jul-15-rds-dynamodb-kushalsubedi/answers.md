## Q1.  Create a privately accessible RDS instance (small size) and use a Customer Managed Key (CMK) with KMS for encryption.

**What is RDS?**
Amazon RDS (Relational Database Service) is a managed database service that simplifies the setup, operation, and scaling of relational databases in the cloud. It provides cost-efficient and resizable capacity while managing time-consuming database administration tasks, allowing developers to focus on their applications.
**What is KMS?**
AWS Key Management Service (KMS) is a managed service that makes it easy to create and control the encryption keys used to encrypt your data. KMS is integrated with other AWS services making it
easy to encrypt data you store in these services and control access to the keys that decrypt it.
**What is CMK?**
A Customer Managed Key (CMK) is a type of encryption key that you create and manage in AWS Key Management Service (KMS). CMKs are used to encrypt and decrypt data, and they provide you with full control over the key lifecycle, including creation, rotation, and deletion. CMKs can be used with various AWS services to secure your data at rest and in transit.

**To create a privately accessible RDS instance with a Customer Managed Key (CMK) using Terraform, you can use the following code:**

steps:
1. Create a KMS key for encryption.
```hcl
resource "aws_kms_key" "rds_cmk" {
  description             = "KMS CMK for RDS encryption (${var.kushal_user})"
  enable_key_rotation     = true
  deletion_window_in_days = 7

  tags = {
    Name    = "${var.kushal_user}-rds-kms"
    Creator = var.kushal_user
  }
}
```
2. Create Rds private subnet group
```hcl
resource "aws_db_subnet_group" "rds_private_subnet_group" {
  name       = "${var.kushal_user}-private-subnet-group"
  subnet_ids = var.private_subnet_ids

  tags = {
    Name    = "RDS Private Subnet Group - ${var.kushal_user}"
    Creator = var.kushal_user
  }
}
```
3. Create a security group for the RDS instance.
```hcl
resource "aws_security_group" "rds_sg" {
  name        = "${var.kushal_user}-rds-sg"
  description = "Allow PostgreSQL access from EC2"
  vpc_id      = data.aws_vpc.kushalvpc.id

  tags = {
    Name    = "${var.kushal_user}-rds-sg"
    Creator = var.kushal_user
  }
}

resource "aws_vpc_security_group_ingress_rule" "rds_postgres_ingress" {
  security_group_id            = aws_security_group.rds_sg.id
  description                  = "Allow EC2 to access RDS PostgreSQL"
  from_port                    = 5432
  to_port                      = 5432
  ip_protocol                  = "tcp"
  referenced_security_group_id = aws_security_group.sg.id
}
```
4. Create Secret manager secret for RDS credentials.
```hcl
resource "aws_secretsmanager_secret" "rds_secret" {
  name        = "rds-db-secret-kushal"
  description = "PostgreSQL credentials for RDS"
  kms_key_id  = aws_kms_key.rds_cmk.id
}

resource "aws_secretsmanager_secret_version" "rds_secret_version" {
  secret_id     = aws_secretsmanager_secret.rds_secret.id
  secret_string = jsonencode({
    username = var.db_user_name
    password = var.db_password
  })
}
```
For Now I have used `db_user_name` and `db_password` as variables, you can set them in your `terraform.tfvars` file or pass them as command line arguments.

5. Create a custom parameter group for the RDS instance.
```hcl
resource "aws_db_parameter_group" "custom_pg_param_group" {
  name        = "custom-pg17-kushal-param-group"
  family      = "postgres17"
  description = "Custom parameter group for PostgreSQL 17"

  tags = {
    Name    = "Custom PG Parameter Group - ${var.kushal_user}"
    Creator = var.kushal_user
  }
}
```
Paramater groups are basically used to set the configuration of the RDS instance, you can set the parameters as per your requirement. like setting the max connections, shared buffers, etc.

6. Create the RDS instance.
```hcl
resource "aws_db_instance" "postgres17" {
  identifier                 = "postgres-${var.kushal_user}"
  engine                     = "postgres"
  engine_version             = "17.5"
  instance_class             = "db.t3.micro"
  allocated_storage          = 20
  storage_type               = "gp3"
  db_name                    = "postgres"
  port                       = var.db_port
  username                   = local.rds_secret_values.username
  password                   = local.rds_secret_values.password
  vpc_security_group_ids     = [aws_security_group.rds_sg.id]
  db_subnet_group_name       = aws_db_subnet_group.rds_private_subnet_group.name
  parameter_group_name       = aws_db_parameter_group.custom_pg_param_group.name
  storage_encrypted          = true
  kms_key_id                 = aws_kms_key.rds_cmk.arn
  publicly_accessible        = false
  multi_az                   = false
  auto_minor_version_upgrade = false
  backup_retention_period    = 0
  deletion_protection        = false
  skip_final_snapshot        = true
  iam_database_authentication_enabled = false



  tags = {
    Name    = "Postgres17-Instance-${var.kushal_user}"
    Creator = var.kushal_user
  }
}

```hcl
resource "aws_instance" "ec2" {
  ami                         = var.ami_id
  instance_type               = var.instance_type
  subnet_id                   = data.aws_subnet.public.id
  key_name                    = data.aws_key_pair.key.key_name
  vpc_security_group_ids      = [aws_security_group.sg.id]
  associate_public_ip_address = true
  availability_zone           = var.availability_zone
  user_data = <<-EOF
              #!/bin/bash
              sudo systemctl enable nginx
              sudo systemctl start nginx
              echo "Hello from EC2 This is ${var.kushal_user}" | sudo tee /usr/share/nginx/html/index.html
              sudo systemctl restart nginx
              EOF

  tags = {
    Name    = "${var.kushal_user}-ec2"
    Creator = var.kushal_user
  }
  #
  # depends_on = [aws_ebs_volume.kushal_volume]
  iam_instance_profile        = aws_iam_instance_profile.ec2_rds_connect_profile.name

}
```
This is the EC2 that i was currently using to connect to the RDS instance, you can use your own EC2 instance or create a new one as per your requirement.

**Lets check wether our RDS is connected to the EC2 instance or not.**
```bash
telnet postgres-kushalsubedi.cmfqow4ewt10.us-east-1.rds.amazonaws.com 5432
```
![alt text](./materials/telnet.png)

WOW port 5432 is open, which means our RDS instance is connected to the EC2 instance.

![alt text](./materials/psql.png)
Okay it is also connected. 

To deploy previous Application i Have created a docker compose file to run the application inside the EC2 instance.

```yaml
services:
  backend1:
    image: kushalsubedi/backend1:v2.0.0
    env_file: ./backend1/.env
    ports:
      - "3000:3000"

  backend2:
    image: kushalsubedi/backend2:v2.0.0
    env_file: ./backend2/.env
    ports:
      - "3001:3001"

  frontend:
    image: kushalsubedi/frontend:v3.0.0
    ports:
      - "80:80"
```
after doing `docker compose up -d` 
![alt text](./materials/dockerup.png)

let's check it in our browser:
![alt text](./materials/application.png)


## Q2. Connect the RDS instance to an EC2 instance, then attempt to connect locally and run the previously developed class application.
To connect the RDS instance to an EC2 instance, you need to ensure that the EC2 instance is in the same VPC and subnet as the RDS instance. You can use the following steps:
1. Create an EC2 instance in the same VPC and subnet as the RDS instance


## Q3. Use AWS Secrets Manager for credential management, and enable both password-based and IAM 
I had to create RDS instance with IAM authentication enabled, which allows you to connect to the database using IAM roles and policies. 
I tried to connect to rds instance using IAM authentication, but I was unable to connect to the RDS instance using IAM authentication.
Because the limitation or RDS and the AWS policy to protect user data was restricting me to modify IAM authentication settings after the RDS instance was created, from terraform i add `iam_database_authentication_enabled = true` in the `aws_db_instance` resource block. but still the EC2 instance was not able to connect to the RDS instance using IAM authentication.
I checked the EC2 instance and i founf `false` when I checked the IAM authentication status using the command:
```bash
 aws rds describe-db-instances --db-instance-identifier postgres-kushalsubedi --query 'DBInstances[0].IAMDatabaseAuthenticationEnabled'
```
It was quite strange, because i had already seted up my RDS instance with IAM authentication enabled in my terraform with following code:
```hcl
data "aws_iam_policy_document" "rds_connect" {
  statement {
    effect = "Allow"
    actions = [
      "rds-db:connect"
    ]
    resources = [
      "arn:aws:rds-db:us-east-1:${data.aws_caller_identity.current.account_id}:dbuser:db-O3GGFM3MREB3R5YGZPOHDYMAM4/kushal"
    ]
  }
}
```
In above code I have created a policy document that allows the IAM user to connect to the RDS instance using the `rds-db:connect` action.

```hcl
resource "aws_iam_role" "ec2_rds_connect_role" {
  name = "${var.kushal_user}-ec2-rds-connect-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect = "Allow",
        Principal = {
          Service = "ec2.amazonaws.com"
        },
        Action = "sts:AssumeRole"
      }
    ]
  })
}
``` 
the above code creates an IAM role that allows the EC2 instance to assume the role and connect to the RDS instance.

And finally 
```terraform
resource "aws_iam_policy" "rds_connect_policy" {
  name   = "${var.kushal_user}-rds-iam-connect"
  policy = data.aws_iam_policy_document.rds_connect.json
}

resource "aws_iam_role_policy_attachment" "attach_rds_connect" {
  role       = aws_iam_role.ec2_rds_connect_role.name
  policy_arn = aws_iam_policy.rds_connect_policy.arn
}

resource "aws_iam_instance_profile" "ec2_rds_connect_profile" {
  name = "${var.kushal_user}-rds-connect-profile"
  role = aws_iam_role.ec2_rds_connect_role.name
}
```
The above code attaches the policy to the IAM role and creates an instance profile that can be used by the EC2 instance to connect to the RDS instance.

**So you have expected it to work**, Fair you should. cause it is the way. and it should work. But it didn't work for me,cause i have already migrated my data to the RDS instance and I was not able to modify the IAM authentication settings after the RDS instance was created.
So what i did was, I created a snapsot of the RDS instance and created a new RDS instance from the snapshot with IAM authentication enabled.
![alt text](./materials/snapsot.png)
with the following code:
```hcl

resource "aws_db_instance" "postgres17" {
  identifier                 = "postgres-${var.kushal_user}"
  engine                     = "postgres"
  engine_version             = "17.5"
  instance_class             = "db.t3.micro"
  allocated_storage          = 20
  storage_type               = "gp3"
  db_name                    = "postgres"
  port                       = var.db_port
  username                   = local.rds_secret_values.username
  password                   = local.rds_secret_values.password
  vpc_security_group_ids     = [aws_security_group.rds_sg.id]
  db_subnet_group_name       = aws_db_subnet_group.rds_private_subnet_group.name
  parameter_group_name       = aws_db_parameter_group.custom_pg_param_group.name
  storage_encrypted          = true
  kms_key_id                 = aws_kms_key.rds_cmk.arn
  publicly_accessible        = false
  multi_az                   = false
  auto_minor_version_upgrade = false
  backup_retention_period    = 0
  deletion_protection        = false
  skip_final_snapshot        = true
  iam_database_authentication_enabled = true
  snapshot_identifier = "postgres-kushalsubedi-backup"



  tags = {
    Name    = "Postgres17-Instance-${var.kushal_user}"
    Creator = var.kushal_user
  }
}
```
After creating the new RDS instance, I was able to connect to the RDS instance using IAM authentication.

so you should do following steps:
1. create Snapsot of the RDS instance
2. destroy the RDS instance
3. create a new RDS instance from the snapshot with IAM authentication enabled. 
4. Attach the IAM role to the EC2 instance.

And all set.

or you can also do `terraform taint aws_db_instance.postgres17` to recreate the RDS instance with IAM authentication enabled.

![alt text](./materials/rds-iam.png)

## Q4. Creating two users one admin and one read only user
To create two users in the RDS instance, you can use the following SQL commands after connecting to your RDS instance:
connect to the RDS instance using psql or any SQL client:
```bash
 psql -h postgres-kushalsubedi.cmfqow4ewt10.us-east-1.rds.amazonaws.com      -U kushal      -d postgres      -W
``` 
provide your secure password when prompted.

```sql
postgres=> CREATE USER admin WITH PASSWORD 'admin';
CREATE ROLE
postgres=> GRANT ALL PRIVILEGES ON DATABASE postgres TO admin;
GRANT
postgres=>
```
Allow the admin user to create databases:
```sql
postgres=> GRANT ALL PRIVILEGES ON DATABASE postgres TO admin;
GRANT
postgres=> GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO admin;
GRANT
postgres=> GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO admin;
```

![alt text](./materials/create-user1.png)

![alt text](./materials/image.png)

Creating readonly user:
```sql
postgres=> CREATE USER readonly WITH PASSWORD 'readonly';
CREATE ROLE
```
Allow the readonly user to connect to the database and read data:

```sql
GRANT CONNECT ON DATABASE postgres TO readonly;
GRANT USAGE ON SCHEMA public TO readonly;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO readonly;
GRANT
GRANT
GRANT
postgres=> ALTER DEFAULT PRIVILEGES IN SCHEMA public
GRANT SELECT ON TABLES TO readonly;
ALTER DEFAULT PRIVILEGES
postgres=> ALTER DEFAULT PRIVILEGES IN SCHEMA public
GRANT SELECT ON TABLES TO readonly;
ALTER DEFAULT PRIVILEGES
```
![alt text](./materials/users.png)
## Testing the users
![alt text](./materials/login-readonly.png)
Permission test for readonly user:
- Try to create a table:
```sql
postgres=> CREATE TABLE test_table (id SERIAL PRIMARY KEY, name TEXT);
ERROR:  permission denied for schema public
LINE 1: CREATE TABLE test_table (id SERIAL PRIMARY KEY, name TEXT);
```
![alt text](./materials/readonlycreate.png)



## Q6. Create a DynamoDB table with on-demand capacity using partition keys and sort keys, then connect to it inside the VPC and access it from an EC2 instance

To create a DynamoDB table with on-demand capacity using partition keys and sort keys, you can use the following Terraform code:
```hcl
resource "aws_dynamodb_table" "example" {
  name         = "Kushal-example-table"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "UserId"
  range_key    = "Timestamp"

  attribute {
    name = "UserId"
    type = "S"
  }

  attribute {
    name = "Timestamp"
    type = "N"
  }

  tags = {
    Name    = "Kushal-example-table"
    Creator = var.Creator
  }
}

resource "aws_vpc_endpoint" "dynamodb_endpoint" {
  vpc_id            = var.vpc_id
  service_name      = "com.amazonaws.${var.region}.dynamodb"
  vpc_endpoint_type = "Gateway"

  route_table_ids = var.private_route_table_ids

  tags = {
    Name    = "Kushal-dynamodb-endpoint"
    Creator = var.Creator
  }
}

```
add the policy in your EC2 instance to allow access to the DynamoDB table:
```hcl
resource "aws_iam_role_policy" "dynamodb_policy" {
  name = "allow-dynamodb-access"
  role = aws_iam_role.ec2_combined_role.name

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect = "Allow",
        Action = [
          "dynamodb:GetItem",
          "dynamodb:PutItem",
          "dynamodb:UpdateItem",
          "dynamodb:DeleteItem",
          "dynamodb:Query",
          "dynamodb:Scan",
          "dynamodb:ListTables"
        ],
        Resource = aws_dynamodb_table.example.arn
      }
    ]
  })
}
``` 
In the above 2 Block of code we created a DynamoDB table with on-demand capacity and a VPC endpoint for DynamoDB to allow access from the EC2 instance inside the VPC.
The EC2 instance can access the DynamoDB table using the AWS SDK or CLI.

I'm using pyhton and boto3 to connect to the DynamoDB table from the EC2 instance:

To put instance in dynamodb table:
```python
import boto3

dynamodb = boto3.resource('dynamodb', region_name='us-east-1')
table = dynamodb.Table('Kushal-example-table')

item = {
    'UserId': 'kushal',     
    'Timestamp': 24,        
    'Location': 'pokhara'  
}

try:
    table.put_item(Item=item)
    print("Item added successfully!")
except Exception as e:
    print("Failed to add item:", e)
```

To get item from the dynamodb table:
```python
import boto3

dynamodb = boto3.resource('dynamodb', region_name='us-east-1')
table = dynamodb.Table('Kushal-example-table')

try:
    response = table.scan(Limit=1)
    print("Success! Got items:", response.get('Items'))
except Exception as e:
    print("Error accessing DynamoDB:", e)
``` 
![alt text](./materials/botoget.png)
This is my Table 
![alt text](./materials/table.png)

![alt text](./materials/ourtable.png)
## Destroying all the resources that we created
To destroy all the resources that we created, you can use the following command:
```bash
terraform destroy -auto-approve
```
This command will destroy all the resources that were created by Terraform in the current directory. The `-auto-approve` flag is used to skip the confirmation prompt and automatically approve the destruction of resources.

## Architectural Diagram
![alt text](./materials/archidiagram.png)
In this architectural diagram, we have an EC2 instance that is connected to a private RDS instance using a security group. The RDS instance is encrypted using a Customer Managed Key (CMK) with KMS for encryption. The EC2 instance can access the RDS instance using the security group and the IAM role attached to it. The DynamoDB table is also accessible from the EC2 instance using a VPC endpoint and the IAM role policy that allows access to the DynamoDB table.