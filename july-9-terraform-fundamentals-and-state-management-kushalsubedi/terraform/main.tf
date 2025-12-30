# data "aws_ami" "this" {
#   most_recent = true
#   owners      = ["amazon"]
#   filter {
#     name   = "architecture"
#     values = ["x86"]
#   }
#   filter {
#     name   = "name"
#     values = [""]
#   }
# }

# Clling S3 module
# module "s3" {
#   source       = "./modules/s3"
#   bucket_name  = "kushal-tf-bucket"
#   creator_name = "kushalsubedi"
# }

# Calling Ec2
module "ec2" {
  source            = "./modules/ec2/"
  ami               = "ami-05ffe3c48a9991133"
  instance_type     = "t2.micro"
  instance_name     = "kushal-ec2"
  availability_zone = "us-east-1a"
  creator_name      = "kushalsubedi"
}


resource "aws_route53_record" "example" {
  zone_id = var.zone_id
  name    = "kushal"
  type    = "A"
  ttl     = "300"
  records = [module.ec2.public_ip]
  depends_on = [module.ec2]
}

resource "aws_s3_bucket" "kushal-replicate-bucket" {
  bucket = "kushal-replicate-bucket"

  tags = {
    Name    = "kushal-replicate-bucket"
    Creator = "kushalsubedi"
  }

}





