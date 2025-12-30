## Assignment 1: EC2 Instance Launch and Security

```
 Objective
Launch a secure EC2 instance with user data, proper IAM, and connectivity settings.

---
```
To create Custom AIM follow the steps below:
-  Go to the IAM console. and create a New EC2 instance First 

![alt text](./materials/create-ec2.png)
![alt text](./materials/create-ec22.png)
- Launch the instance with the following settings:
  - Instance type: `t2.micro`
  - AMI: Select a custom AMI of your choice.
  - Security Group: Create a new security group with the following rules:
    - Allow SSH (port 22) from your IP only.
    - Allow HTTP (port 80) from anywhere.

- SSH into the instance and install Nginx 
```bash
sudo yum install nginx -y
```

![alt text](./materials/nginx-ins.png)

Now go to the Ec2 console and create a new AMI from the instance you just created.

![alt text](./materials/new-image.png)
Fill up the required fields and click on Create Image.
![alt text](./materials/my-ami.png)

## Launch your AMI 
- Go to the EC2 console and click on "Launch Instance".
- Select the AMI you just created.
- Choose the instance type `t2.micro`. 
![alt text](./materials/my-ec2.png)
- Create a new security group with the following rules:
  - Allow SSH (port 22) from your IP only.
  - Allow HTTP (port 80) from anywhere.
  ![alt text](./materials/my-sg.png)

- Provide User Data to install Nginx and display "Hello from EC2" on the homepage:
```bash
#!/bin/bash
echo "Hello from EC2 This is KUSHAL" | sudo tee /usr/share/nginx/html/index.html
```
since we have already installed Nginx in the previous step, we don't need to install it again.

## Adding User data to write into html file 
![alt text](./materials/user-data.png)
![alt text](./materials/user-data.png)
![alt text](/materials/userdata.png)

## Curl 
![alt text](./materials/curl.png)


## Q2. 
```markdown
##  Tasks


1. **Create a new EBS volume**:
   - Type: `gp3`
   - Size: `10 GiB`
   - **Encryption**: Enabled using a **Customer-Managed KMS Key (CMK)**

2. **Attach** the volume to your **EC2 instance**.

3. **Format** the volume and **mount** it to `/data`.

4. **Create a test file** in the mounted directory.

```
---
steps:
1. **Create new Key**:
Go to the KMS console and create a new Customer-Managed Key (CMK) with the following settings:
   - Key type: Symmetric
   - Key usage: Encrypt and decrypt
   - Key policy: Allow your IAM user to use the key.
![alt text](./materials/key1.png)

2. **Give alias to the key**:
   - Go to the KMS console and select the key you just created.
   - Click on "Add alias" and provide an alias for the key.
   - ![alt text](./materials/alias.png)
3. **give admimistrative permissions**:
   - Select your IAM user and attach the user to the key.
   ![alt text](./materials/key2.png)
4. **Attach key usage permissions to users**:
    - I have attached the key usage permissions to my IAM user.
    ![alt text](./materials/key3.png)
5. **Edit key policy if needed**:
![alt text](./materials/key4.png)
Make sure your user have create, list and revoke permissions.
![alt text](./materials/key5.png)

6. **Verify the summary**:
    ![alt text](./materials/key6.png)
and create the key.

## Now Create a new EBS volume
- GO to instance and click on "Create Volume".
![alt text](./materials/vol1.png)
- **Encrypt the volume** using the Customer-Managed KMS Key (CMK) you created earlier.
![alt text](./materials/vol2.png)

- **attach the volume** to your EC2 instance.
![alt text](./materials/vol3.png)
![alt text](./materials/vol4.png)

## Format the volume and mount it to `/data`
- SSH into your EC2 instance and run the following commands:
 ```bash
- sudo mkfs.xfs  /dev/xvdf
- sudo mkdir /data
- sudo mount /dev/xvdf /data
```
![](./materials/formatv1.png)
![alt text](./materials/format-v2.png)
show the mounted volume
```bash
df -h
```
![alt text](./materials/format-v3.png)

## writing Data to the mounted volume
![alt text](./materials/writinf-data.png)
```bash
[ec2-user@ip-10-0-2-255 ~]$ echo "This data will be available at data"| sudo tee /data/text.txt
This data will be available at data
```
```bash
[ec2-user@ip-10-0-2-255 ~]$ cd /data
[ec2-user@ip-10-0-2-255 data]$ ls
text.txt
[ec2-user@ip-10-0-2-255 data]$ cat text.txt
This data will be available at data
[ec2-user@ip-10-0-2-255 data]$
```

## Q3. Applying Ec2 Instance, EBS Volume, and KMS Key using Terraform

Since We have already created the EC2 instance, EBS volume, and KMS key using the AWS console, we will now apply these resources using Terraform.
Breaing Down the steps in terraform code:
- Define the provider and region.
```terraform
-------------------------main.tf-----------------------------
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.10"
    }
    http = {
      source = "hashicorp/http"
    }
  }
  required_version = ">= 1.12"
}

provider "aws" {
  region = "us-east-1"

  default_tags {
    tags = {
      Creator = "kushalsubedi"
    }
  }
}

```

- First We need a VPC to launch our EC2 instance, so we will use datablock to get the VPC ID.
```terraform
-------------------------main.tf-----------------------------
data "aws_vpc" "kushalvpc" {
  filter {
    name   = "tag:Name"
    values = ["group-b"]
  }
}
``` 
- Get the subnet Id also from the data block. 
```terraform 
-------------------------main.tf-----------------------------
data "aws_subnet" "public" {
  filter {
    name   = "tag:Name"
    values = ["group-b-public-subnet-a"]
  }

  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.kushalvpc.id]
  }
}
```
Here i'm Targeting the public subnet of the VPC that we get from the earlier step.
- Now lets create Security Group, and allow SSH and HTTP ingres rules.
```terraform
-------------------------main.tf-----------------------------
resource "aws_security_group" "sg" {
  name        = "kushal-sg-tf"
  description = "sg for ec2 kushal"
  vpc_id      = data.aws_vpc.kushalvpc.id
  tags = {
    Name    = "kushal-sg-tf"
    Creator = "kushalsubedi"
  }
}

resource "aws_vpc_security_group_ingress_rule" "ssh_ingress" {
  security_group_id = aws_security_group.sg.id
  description       = "Allow SSH"
  from_port         = 22
  to_port           = 22
  ip_protocol       = "tcp"
  prefix_list_id    = "pl-0e4bcff02b13bef1e"
}

resource "aws_vpc_security_group_ingress_rule" "http_ingress" {
  security_group_id = aws_security_group.sg.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "allow_all_outbound" {
  security_group_id = aws_security_group.sg.id
  description       = "Allow all outbound"
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}
```
Here we have created a security group with the name `kushal-sg-tf` and allowed SSH and HTTP ingress rules. The egress rule allows all outbound traffic.
**Our task was to connect the EC2 without using keypair** : SO i have used `prefix_list_id` , which provide us a way to connect to the EC2 instance without using a keypair using EC2 Instance Connect.
**What are prefix lists?**
Prefix lists are a way to manage and reference sets of CIDR blocks in AWS. They allow us to create a reusable list of IP address ranges that can be used in security group rules, route tables, and other networking configurations. This simplifies management and reduces the risk of errors when specifying multiple CIDR blocks.
example of prefix list:

```terraform
------ example of prefix list -------------------
resource "aws_ec2_managed_prefix_list" "example" {
  name           = "All VPC CIDR-s"
  address_family = "IPv4"
  max_entries    = 5

  tags = {
    Env = "live"
  }
}

resource "aws_ec2_managed_prefix_list_entry" "entry_1" {
  cidr           = aws_vpc.example.cidr_block
  description    = "Primary"
  prefix_list_id = aws_ec2_managed_prefix_list.example.id
}
```
To get the prefix list ID, you can use the AWS CLI command:
```bash
❯ aws ec2 describe-managed-prefix-lists \
  --query 'PrefixLists[*].{Name:PrefixListName,Id:PrefixListId}' \
  --region us-east-1
[
    {
        "Name": "com.amazonaws.us-east-1.dynamodb",
        "Id": "pl-02cd2c6b"
    },
    {
        "Name": "com.amazonaws.us-east-1.ipv6.route53-healthchecks",
        "Id": "pl-05c0959a59362110e"
    },
    {
        "Name": "com.amazonaws.us-east-1.route53-healthchecks",
        "Id": "pl-062e1d6f8317caab5"
    },
    {
        "Name": "com.amazonaws.us-east-1.ipv6.vpc-lattice",
        "Id": "pl-073555187c4e6ccf2"
    },
    {
        "Name": "com.amazonaws.us-east-1.vpc-lattice",
        "Id": "pl-07cbd8b5e26960eac"
    },
    {
        "Name": "com.amazonaws.us-east-1.ipv6.ec2-instance-connect",
        "Id": "pl-09f90e410b133fe9f"
    },
    {
        "Name": "com.amazonaws.us-east-1.ec2-instance-connect",
        "Id": "pl-0e4bcff02b13bef1e"
    },
    {
        "Name": "com.amazonaws.global.groundstation",
        "Id": "pl-0e5696d987d033653"
    },
    {
        "Name": "com.amazonaws.global.cloudfront.origin-facing",
        "Id": "pl-3b927c52"
    },
    {
        "Name": "com.amazonaws.us-east-1.s3",
        "Id": "pl-63a5400a"
    },
    {
        "Name": "com.amazonaws.us-east-1.s3express",
        "Id": "pl-d928c6b0"
    }
]

```
From this prefix list, I have used the `IPV4` prefix list ID `pl-0e4bcff02b13bef1e` for EC2 Instance Connect.

**Creating KMS key**:
```terraform
-------------------------main.tf-----------------------------
resource "aws_kms_key" "ebs_kms" {
  description         = "KMS key for Kushal EBS volume"
  enable_key_rotation = true

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Sid    = "AllowKushalFullAccess",
      Effect = "Allow",
      Principal = {
        AWS = "arn:aws:iam::702865854817:user/kushalsubedi"
      },
      Action   = "kms:*",
      Resource = "*"
    }]
  })

  tags = {
    Name    = "kushal-ebs-kms"
    Creator = "kushalsubedi"
  }
}
```
In above code, we have created a KMS key for EBS volume encryption with the name `kushal-ebs-kms` and allowed full access to the IAM user `kushalsubedi`. KMS keys are used to encrypt and decrypt data in AWS services, including EBS volumes. The key policy defines who can use the key and what actions they can perform.
- Next we have to create an EBS with 10 GiB size and attach it to the EC2 instance.

**Creating EBS** 
```terraform
-------------------------main.tf-----------------------------
resource "aws_ebs_volume" "kushal_volume" {
  availability_zone = "us-east-1a"
  size              = 10
  type              = "gp3"
  iops              = 3000
  encrypted         = true
  kms_key_id        = aws_kms_key.ebs_kms.arn
  tags = {
    Name    = "kushal-ebs-volume"
    Creator = "kushalsubedi"
  }
}

``` 
In the above code, We have created an EBS volume with the name `kushal-ebs-volume`, size of `10 GiB`, type `gp3`, and encrypted it using the KMS key we created earlier. The `iops` parameter is set to `3000` which is simply 3000 I/O operations per second. 

**Creating EC2 Instance**:
We haven't yet created the EC2 instance, so let's create the instance first. our requirements was to pass user data to the instance. I have passed some user data for HTTP and also we have to format the EBS volume and mount it to `/data` directory.
```terraform
-------------------------main.tf-----------------------------
resource "aws_instance" "ec2" {
  ami                         = "ami-03966ae2786f03525"
  instance_type               = "t2.micro"
  subnet_id                   = data.aws_subnet.public.id
  key_name                    = data.aws_key_pair.key.key_name
  vpc_security_group_ids      = [aws_security_group.sg.id]
  associate_public_ip_address = true
  availability_zone           = "us-east-1a"

  user_data = <<-EOF
              #!/bin/bash
               sudo systemctl enable nginx 
               sudo systemctl start nginx

               echo "Hello from EC2 This is KUSHAL" | sudo tee /usr/share/nginx/html/index.html
               sudo systemctl restart nginx

               # Format and mount the EBS volume
              mkfs.ext4 /dev/xvdf
              mkdir /data
              mount /dev/xvdf /data

              echo "/dev/xvdf /data ext4 defaults,nofail 0 2" >> /etc/fstab 
              EOF

  tags = {
    Name    = "kushal-ec2"
    Creator = "kushalsubedi"
  }

  depends_on = [aws_ebs_volume.kushal_volume]
}
```
The above code creates an EC2 instance with the name `kushal-ec2`, using the AMI `"ami-03966ae2786f03525"` which is my costum ami which was created **@Q1**, instance type `t2.micro`, and associates it with the security group we created earlier. The user data script updates the system, installs Nginx, and writes "Hello from EC2 This is KUSHAL" to the Nginx index page. It also formats the EBS volume and mounts it to `/data` directory.
later I have added fstab entry to make sure the EBS volume is mounted automatically on instance reboot.
We have used `depends_on` to ensure that the EBS volume is created before the EC2 instance is launched.

## let us test wether our EC2 instance is running or not 
**lets check it on the console :)**
![alt text](./materials/running.png)
We can see that our EC2 is running
**lets try to connect to the EC2 instance using EC2 Instance Connect**:
![alt text](./materials/ec2-connect.png)
**make sure our user data is working**:
![alt text](./materials/web1.png)

![alt text](./materials/connecting-ec2.png)
also our EBS volume is mounted to `/data` directory. we can see that on the EC2 instance.
![alt text](./materials/dfh.png)