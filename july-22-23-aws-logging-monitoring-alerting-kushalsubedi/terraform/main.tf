terraform {
  required_version = ">= 1.5"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.region
}

data "aws_region" "current" {}
data "aws_caller_identity" "current" {}

resource "aws_iam_role" "ecs_task_execution_role" {
  name = "ecsTaskExecutionRole_${var.kushal_user}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Effect = "Allow",
      Principal = {
        Service = "ecs-tasks.amazonaws.com"
      },
      Action = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "ecs_execution_attach" {
  role       = aws_iam_role.ecs_task_execution_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

resource "aws_iam_role" "ecs_task_role" {
  name = "ecsTaskRole_${var.kushal_user}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Effect = "Allow",
      Principal = {
        Service = "ecs-tasks.amazonaws.com"
      },
      Action = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy" "ecs_task_ssm_access" {
  name = "ecsTaskSSMAccess"
  role = aws_iam_role.ecs_task_role.id

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect = "Allow",
        Action = [
          "ssmmessages:CreateControlChannel",
          "ssmmessages:CreateDataChannel",
          "ssmmessages:OpenControlChannel",
          "ssmmessages:OpenDataChannel",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ],
        Resource = "*"
      },
      {
        Effect = "Allow",
        Action = [
          "secretsmanager:GetSecretValue"
        ],
        Resource = "*"
      },
      {
        Effect = "Allow",
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ],
        Resource = "arn:aws:logs:${var.region}:${data.aws_caller_identity.current.account_id}:log-group:/aws/ecs/*"
      }
    ]
  })
}

module "logging" {
  source = "./modules/logging/"
}

module "alb" {
  source              = "./modules/alb"
  kushal_user         = var.kushal_user
  public_subnet_ids   = var.public_subnet_ids
  domain              = var.domain
  alb_certificate_arn = var.alb_certificate_arn
  vpc_id              = var.vpc_id
}

module "rds" {
  source             = "./modules/rds"
  kushal_user        = var.kushal_user
  sg_id              = module.alb.alb_sg_id
  db_port            = var.db_port
  db_user_name       = var.db_user_name
  db_password        = var.db_password
  private_subnet_ids = var.private_subnet_ids
  rds_kms_key_arn    = var.rds_kms_key_arn
  vpc_id             = var.vpc_id
}

module "backend1" {
  source = "./modules/ecs"

  container_definitions = [
    {
      name      = "backend1"
      image     = "702865854817.dkr.ecr.${var.region}.amazonaws.com/${var.kushal_user}/backend1"
      cpu       = 256
      memory    = 512
      essential = true
      environment = [
        { name = "DB_HOST", value = var.db_host },
        { name = "DB_PORT", value = tostring(var.db_port) },
        { name = "DB_USER", value = var.db_user_name },
        { name = "DB_PASSWORD", value = var.db_password },
        { name = "DB_CLIENT", value = "pg" },
        { name = "CLERK_PUBLISHABLE_KEY", value = var.clerk_publishable_key },
        { name = "CLERK_SECRET_KEY", value = var.clerk_secret_key },
        { name = "NODE_ENV", value = "prod" },
        { name = "PORT", value = "3000" },
        { name = "FRONTEND_URL", value = var.frontend_url }
      ]
      portMappings = [
        {
          containerPort = 3000
          hostPort      = 3000
          protocol      = "tcp"
        }
      ]
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          awslogs-group         = module.logging.log_group_name
          awslogs-region        = data.aws_region.current.name
          awslogs-stream-prefix = "backend1"
        }
      }
    }
  ]

  cluster_name       = var.cluster_name
  task_family        = "${var.kushal_user}-backend1-task"
  task_cpu           = "256"
  task_memory        = "512"
  execution_role_arn = aws_iam_role.ecs_task_execution_role.arn
  task_role_arn      = aws_iam_role.ecs_task_role.arn
  service_name       = "backend1-service"
  desired_count      = 1
  subnet_ids         = var.subnet_ids
  security_group_ids = [module.alb.alb_sg_id]
  load_balancers = [
    {
      target_group_arn = module.alb.target_group_backend1_arn
      container_name   = "backend1"
      container_port   = 3000
    }
  ]
  cloudwatch_log_group = var.log_group
  tags                 = var.tags
}

module "backend2" {
  source = "./modules/ecs"

  container_definitions = [
    {
      name      = "backend2"
      image     = "702865854817.dkr.ecr.${var.region}.amazonaws.com/${var.kushal_user}/backend2"
      cpu       = 256
      memory    = 512
      essential = true
      environment = [
        { name = "DB_HOST", value = var.db_host },
        { name = "DB_PORT", value = tostring(var.db_port) },
        { name = "DB_USER", value = var.db_user_name },
        { name = "DB_PASSWORD", value = var.db_password },
        { name = "DB_CLIENT", value = "pg" },
        { name = "CLERK_PUBLISHABLE_KEY", value = var.clerk_publishable_key },
        { name = "CLERK_SECRET_KEY", value = var.clerk_secret_key },
        { name = "NODE_ENV", value = "prod" },
        { name = "PORT", value = "3001" },
        { name = "FRONTEND_URL", value = var.frontend_url }
      ]
      portMappings = [
        {
          containerPort = 3001
          hostPort      = 3001
          protocol      = "tcp"
        }
      ]
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          awslogs-group         = module.logging.log_group_name
          awslogs-region        = data.aws_region.current.name
          awslogs-stream-prefix = "backend2"
        }
      }
      
    }
  ]

  cluster_name       = var.cluster_name
  task_family        = "${var.kushal_user}-backend2-task"
  task_cpu           = "256"
  task_memory        = "512"
  execution_role_arn = aws_iam_role.ecs_task_execution_role.arn
  task_role_arn      = aws_iam_role.ecs_task_role.arn
  service_name       = "backend2-service"
  desired_count      = 1
  subnet_ids         = var.subnet_ids
  security_group_ids = [module.alb.alb_sg_id]
  load_balancers = [
    {
      target_group_arn = module.alb.target_group_backend2_arn
      container_name   = "backend2"
      container_port   = 3001
    }
  ]
  cloudwatch_log_group = var.log_group
  tags                 = var.tags
}

module "frontend_static_site" {
  source        = "./modules/s3"
  region        = var.region
  bucket_name   = var.frontend_bucket_name
  custom_domain = var.domain
  creator       = var.kushal_user
}

module "route53_subdomains" {
  source       = "./modules/route53"
  domain       = var.domain
  zone_id      = var.route53_zone_id
  alb_dns_name = module.alb.alb_dns_name
  alb_zone_id  = module.alb.alb_zone_id
}
