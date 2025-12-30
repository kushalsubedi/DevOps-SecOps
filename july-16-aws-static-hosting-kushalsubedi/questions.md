1. Create sub domain(your-name.devsecops.prajeshpradhan.com.np)
   - Create a wildcard ACM for your sub-domain
3. Create s3 with versioning enabled to host the front end application but with s3 Static website hosting. 
4. Using Terraform Modules:
   - Create a S3 Bucket and AWS Cloudfront to host your front end application, do not make the s3 bucket public and enforce SSL
   - Keep the Alias name your-name.devsecops.prajeshpradhan.com.np
   - Use your ACM Certificate
   - Create a record in your subdomain and point it to cloudfront.
4. Explain the advantages of using CloudFront with S3 have over using S3 alone for static content. 
5. How do Cloudfront Functions enhance the performance of website hosted on s3. Explain
6. Deploy frontend using AWS Amplify Hosting.
