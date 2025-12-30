region                = "us-east-1"
kushal_user           = "kushalsubedi"
vpc_id                = "vpc-0b264089866467daa"
alb_certificate_arn   = "arn:aws:acm:us-east-1:702865854817:certificate/c429f276-7925-481f-b20e-b7964b8b63fb"
rds_kms_key_arn       = "arn:aws:kms:us-east-1:702865854817:key/31afcc52-5de4-419f-ad18-637b52e542f2"
db_port               = 5432
db_user_name          = "postgres"
db_password           = "P_ssw0rd123"
db_host               = "postgres-kushalsubedi.cmfqow4ewt10.us-east-1.rds.amazonaws.com"
clerk_publishable_key = "pk_test_bWFzdGVyLWFpcmVkYWxlLTU4LmNsZXJrLmFjY291bnRzLmRldiQ"
clerk_secret_key      = "sk_test_MXnoSkWwo7j9ZM5mmBWlTksHaMmsXo5flIuiQdim7d"
frontend_url          = "https://kushalsubedi.devsecops.prajeshpradhan.com.np"
frontend_bucket_name  = "kushal-frontend-static-site"
domain                = "kushalsubedi.devsecops.prajeshpradhan.com.np"
route53_zone_id       = "Z0136116163SKEZDXFZ5"
log_group             = "/ecs/kushalsubedi"
cluster_name          = "kushalsubedi-cluster"

public_subnet_ids = [
  "subnet-0107e7ec8f1ff8dc6",
  "subnet-092775186223b72ed",
  "subnet-08d47f32b9526825b"
]

private_subnet_ids = [
  "subnet-032768b23fa6a4424",
  "subnet-01543cf34ff013e81",
  "subnet-0cbd8407073cbc0e9"
]

subnet_ids = [
  "subnet-0107e7ec8f1ff8dc6",
  "subnet-092775186223b72ed",
  "subnet-08d47f32b9526825b"
]

tags = {
  Environment = "dev"
  Owner       = "kushalsubedi"
}
