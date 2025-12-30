module "frontend_static_site" {
  source        = "./modules/s3_cloudfront"
  region        = "us-east-1"
  bucket_name   = "kushal-frontend-static-site"
  custom_domain = "kushalsubedi.devsecops.prajeshpradhan.com.np"
  creator       = "kushalsubedi"
}
