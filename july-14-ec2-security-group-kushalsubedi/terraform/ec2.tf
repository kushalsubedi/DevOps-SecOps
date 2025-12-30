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
      Creator = var.kushal_user
    }
  }
}

data "aws_vpc" "kushalvpc" {
  filter {
    name   = "tag:Name"
    values = [var.vpc_name]
  }
}

data "aws_subnet" "public" {
  filter {
    name   = "tag:Name"
    values = [var.subnet_name]
  }

  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.kushalvpc.id]
  }
}

data "aws_key_pair" "key" {
  key_name = var.key_pair_name
}

resource "aws_security_group" "sg" {
  name        = "${var.kushal_user}-sg-tf"
  description = "sg for ec2 ${var.kushal_user}"
  vpc_id      = data.aws_vpc.kushalvpc.id

  tags = {
    Name    = "${var.kushal_user}-sg-tf"
    Creator = var.kushal_user
  }
}

data "aws_caller_identity" "current" {}

resource "aws_vpc_security_group_ingress_rule" "ssh_ingress" {
  security_group_id = aws_security_group.sg.id
  description       = "Allow SSH"
  from_port         = 22
  to_port           = 22
  ip_protocol       = "tcp"
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_vpc_security_group_ingress_rule" "http_ingress" {
  security_group_id = aws_security_group.sg.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
}
resource "aws_vpc_security_group_ingress_rule" "http_port_forward" {
  security_group_id = aws_security_group.sg.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 8000
  to_port           = 8000
  ip_protocol       = "tcp"
}
resource "aws_vpc_security_group_ingress_rule" "backend1" {
  security_group_id = aws_security_group.sg.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 3000
  to_port           = 3000
  ip_protocol       = "tcp"
}
resource "aws_vpc_security_group_ingress_rule" "backend2" {
  security_group_id = aws_security_group.sg.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 3001
  to_port           = 3001
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "allow_all_outbound" {
  security_group_id = aws_security_group.sg.id
  description       = "Allow all outbound"
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}

# resource "aws_kms_key" "ebs_kms" {
#   description         = "KMS key for ${var.kushal_user} EBS volume"
#   enable_key_rotation = true
#
#   policy = jsonencode({
#     Version = "2012-10-17",
#     Statement = [{
#       Sid    = "AllowKushalFullAccess",
#       Effect = "Allow",
#       Principal = {
#         AWS = "arn:aws:iam::702865854817:user/${var.kushal_user}"
#       },
#       Action   = "kms:*",
#       Resource = "*"
#     }]
#   })
#
#   tags = {
#     Name    = "${var.kushal_user}-ebs-kms"
#     Creator = var.kushal_user
#   }
# }

# resource "aws_ebs_volume" "kushal_volume" {
#   availability_zone = var.availability_zone
#   size              = var.volume_size
#   type              = var.volume_type
#   iops              = var.iops
#   encrypted         = true
#   kms_key_id        = aws_kms_key.ebs_kms.arn
#
#   tags = {
#     Name    = "${var.kushal_user}-ebs-volume"
#     Creator = var.kushal_user
#   }
# }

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

# resource "aws_volume_attachment" "kushal_attach" {
#   device_name  = "/dev/xvdf"
#   volume_id    = aws_ebs_volume.kushal_volume.id
#   instance_id  = aws_instance.ec2.id
#   force_detach = true
# }

resource "aws_iam_role" "ec2_combined_role" {
  name = "${var.Name}-ec2-combined-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Effect    = "Allow",
      Principal = { Service = "ec2.amazonaws.com" },
      Action    = "sts:AssumeRole"
    }]
  })

  tags = {
    Name    = "${var.Name}-ec2-combined-role"
    Creator = var.Creator
  }
}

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

resource "aws_iam_instance_profile" "ec2_combined_profile" {
  name = "${var.Name}-ec2-combined-profile"
  role = aws_iam_role.ec2_combined_role.name
}

