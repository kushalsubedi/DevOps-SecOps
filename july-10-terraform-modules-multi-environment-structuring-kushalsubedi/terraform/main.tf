

module "s3" {
  source       = "./modules/s3"
  bucket_name  = local.bucket_name
  creator_name = local.creator_name
}

module "ec2" {
  source            = "./modules/ec2/"
  ami               = local.ami_id
  instance_type     = "t2.micro"
  instance_name     = "kushal-ec2-${local.environment_name}"
  availability_zone = local.availability_zone
  creator_name      = local.creator_name
  subnet_id         = var.subnet_id
}








