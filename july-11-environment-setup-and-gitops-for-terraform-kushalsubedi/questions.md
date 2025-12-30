## Refine multi-env setup:

### Create two terraform projects with different backends:
- Launch an EC2 instance
- Launch an S3 bucket. Using terraform_remote_state, get the arn of the EC2 instance from another project and add a policy in S3 bucket such that only that particular EC2 instance can write files to that bucket.

## Github actions workflow:
- Write github workflows that satisfies all requirements in slide #8. Follow guidelines in slides #9 - #13
