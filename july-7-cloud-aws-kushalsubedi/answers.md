## AWS
Aws stands for Amazon Web Services, which is a subsidiary of Amazon providing on-demand cloud computing platforms and APIS like computing power, storage, database, etc. It was introducted by amazon in 2002.

## AWS IAM vs S3 policies
1. IAM policy
   - IAM policies are used to manage permissions for AWS services and resources.
   - They can be attached to users, groups, or roles.
   - IAM policies are written in JSON format and define what actions are allowed or denied on specific resources.
   - IAM policies are also used to create fine-grained access control for AWS services.
   - Example: An IAM policy can allow a user to read from an S3 bucket but not write to it.
   we can create a IAM policy in AWS by using AWS Management CONSOLE
   on console
    1. Go to the IAM service Dashboard.
     ![alt text](./materials/IAMdashboard.png)
    2. Click on "Policies" in the left sidebar.
    3. Click on the "Create policy" button.
    4. Choose the "JSON" tab to write wer policy in JSON format.
    5. Write wer policy in JSON format, specifying the actions, resources, and conditions
    In this example i'm creating policy for EC2 service to allow EC2 to read and write to s3 bucket
    ```json
    {
        "Version": "2012-10-17",
        "Statement": [
            {
                "Effect": "Allow",
                "Action": [
                    "s3:GetObject",
                    "s3:PutObject"
                ],
      "Resource": [
        "arn:aws:s3:::*",
        "arn:aws:s3:::*/*"
      ]            }
        ]
    }
    ```
![alt text](./materials/EC2.png)
in this IAM policy, we are allowing the EC2 service to perform `GetObject` and `PutObject` actions on all objects in the specified S3 bucket.

__we can also visually create IAM policies using the AWS Management Console. by clicking visual buttom and by selecting options__
**S3 bucket policy**
After we create a policy, we can attach that policy to resources
this is my created policy.
![alt text](./materials/policy.png)
**s3 bucket policy**
 - S3 bucket policies are specific to Amazon S3 and are used to manage access to S3 buckets and objects.
 - We can attach S3 bucket policies directly to the bucket.
- we can also write S3 bucket policies in JSON format, similar to IAM policies.
- S3 bucket policy are specifically designed to control access to S3 resources from inside or outside of AWS.
- Create a bucket and click on edit bucket policy
- we can write wer bucket policy in JSON format, specifying the actions, resources, and conditions
- Example: An S3 bucket policy can allow public read access to all objects in a bucket
```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "AllowReadOnlyAccessToBucketObjects",
      "Effect": "Allow",
      "Principal": "*",
      "Action": "s3:GetObject",
      "Resource": "arn:aws:s3:::kushal-bucket-aws-s3/*"
    }
  ]
}
```
![alt text](materials/Bucket.png)

## Q2. Cross-region policy to grant an EC2 instance in AWS region A access to an S3 bucket in AWS region B

To configure a cross-region policy that grants an EC2 instance in AWS region A access to an S3 bucket in AWS region B, we need to create an IAM role with a policy that allows access to the S3 bucket. Here’s how we can do it.
1. **Create an IAM Role in Region A**:
   - Go to the IAM service in the AWS Management Console.
   - Click on "Roles" and then "Create role".
   - Choose "EC2" as the trusted entity type.
   - Click "Next: Permissions".
   - Click on "Create policy" to create a new policy.
   - Use the following JSON policy to allow access to the S3 bucket in region B:
    ```json
    {
        "Version": "2012-10-17",
        "Statement": [
            {
                "Effect": "Allow",
                "Action": [
                    "s3:GetObject",
                    "s3:ListBucket"
                ],
                "Resource": [
                    "arn:aws:s3:::wer-bucket-name",
                    "arn:aws:s3:::wer-bucket-name/*"
                ]
            }
        ]
    }
    ```
I have created a bucker in ohio
![alt text](materials/ohio.png)
Now i'll create a ec2 instance in N. Virginia region and attach the role to it
![alt text](materials/N.VEC2.png)

I have attached the policy that i have created in previous step. If we check the policy, i have created policy for EC2 service to allow EC2 to read and write to s3 bucket this policy is in IAM service. as we have followed the steps above
```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "AllowReadOnlyAccessToBucketObjects",
      "Effect": "Allow",
      "Principal": "*",
      "Action": "s3:GetObject",
    "Resource": [
        "arn:aws:s3:::kushal-ohio-bucket",
      ]

    }
  ]
}
```

checking s3 bucket access from EC2 instance
```bash
aws s3 ls --region us-east-2
```
![alt text](./materials/bucketss.png)


This command lists the contents of the S3 bucket in region B from the EC2 instance in

We can see that we can ls and list the buckets of ohio region.
writing helloworld.txt file to s3 bucket
```bash
echo "Hello World" > helloworld.txt
aws s3 cp helloworld.txt s3://kushal-ohio-bucket/
```
![alt text](materials/helloworld.png)
I can see that the file is uploaded to the s3 bucket in ohio region from EC2 instance in N. Virginia region.
![alt text](materials/ohiolepayo.png)

## Q3. Activating MFA for wer AWS account User
To activate Multi-Factor Authentication (MFA) for wer AWS account user, follow these steps
1. **Go to aws Management Console**:
   - Sign in to the AWS Management Console.
   - Navigate to the IAM service.
   - search for MFA in the search bar
![mfa1](materials/mfa1.png)
In this picture their was no iam policy for user to add MFA so we consult to our coordinator and he created a policy for us to add MFA

on device name add wer device name and click on next
![mfa2](materials/mfa2.png)
select MFA type, in this case i have selected mobile app authenticator
![mfa3](materials/mfa3.png)
- Follow the instructions to scan the QR code with wer authenticator app (e.g., Google Authenticator, Authy, etc.).
- Enter the code generated by the app to verify the MFA
![mfa4](materials/mfa4.png)

### Deleting S3 bucket 
- Empty the bucket by deleting all objects in it.
![alt text](./materials/Empty.png)
- Delete your bucket
![alt text](./materials/deletebucket.png)
## Q4. Types and difference between various Policy Principles
AWS IAM policies can be attached to users, groups, or roles. Here are the types of policy principals and their differences:
1. **User**:
   - A user is an individual identity in AWS.
   - Users can have their own set of permissions and can be assigned to groups. for example (Fellowship users in our case)
   - Users can access AWS services and resources based on the permissions granted to them.
   ![alt text](./materials/users.png)
2. **Group**:
   - A group is a collection of IAM users.
   - Groups allow we to manage permissions for multiple users at once (all fellow users have same permissions).
   - When a policy is attached to a group, all users in that group inherit the permissions defined in the policy.
   ![alt text](./materials/group.png)
3. **Role**:
   - A role is an IAM identity that we can create in wer AWS account that has specific permissions.
   - Roles are not associated with a specific user or group; instead, they can be assumed by users, applications, or services.
   - Roles are often used for cross-account access or to grant permissions to AWS services (like EC2, Lambda, etc.) to perform actions on wer behalf.
   

5. **Federated Principal**
    - It is used to allow users from external identity providers to access AWS. for example github actions.

6. **Cannonical User ID**:
   - A Canonical User ID is a unique identifier for an AWS account.
   - It is used in S3 bucket policies to grant access to specific AWS accounts.

## Q5. Example policy for OIDC role (GitHub Actions)
To create an OIDC role for GitHub Actions, we need to create an IAM role with a trust policy that allows GitHub Actions to assume the role. Here’s an example of how to create such a role
example:

lets set AWS OIDC Identity provider. First go to IAM and identity providers as provider details select
OpenID connect. Use https://token.actions.githubusercontent.com as provider url and set
audience to sts.amazonaws.com. The can be tagged as well for easier identification.
![alt text](./materials/oidc.png)
after creating the OIDC provider, we can use it in our github actions workflow file to assume the role.
```yaml
name: Deploy to AWS
on:

   push:
      branches:
         - main
jobs:
   deploy:
      runs-on: ubuntu-latest
      steps:
         - name: Checkout code
           uses: actions/checkout@v2
         - name: Set up AWS CLI
           uses: aws-actions/configure-aws-credentials@v1
             with:
               aws-access-key-id: ${{ secrets.AWS_ACCESS_KEY_ID }}
               aws-secret-access-key: ${{ secrets.AWS_SECRET_ACCESS_KEY }}
               aws-region: us-east-1
         - name: Deploy to AWS
           run: |    
             aws s3 cp ./my-app s3://my-bucket --recursive
```
In this example, we are using the `aws-actions/configure-aws-credentials` action to set up the AWS CLI with the credentials from GitHub secrets. The `aws s3 cp` command is used to copy the contents of the `my-app` directory to the specified S3 bucket. The OIDC provider allows GitHub Actions to assume the role and perform actions on AWS resources
without needing to store AWS credentials in the repository.

## Q6. Create and check cross account bucket policy for cross region bucket access. If limited by access, write the policy and submit.
An AWS account—for example, Account A—can grant another AWS account, Account B, permission to access its resources such as buckets and objects. Account B can then delegate those permissions to users in its account. In this example scenario, a bucket owner grants cross-account permission to another account to perform specific bucket operations.


![alt text](./materials/cross-user.png)

- Create a bucket in your region 
- Upload an object to the bucket.
- Create a bucket policy that grants the other account permission to access the bucket and its objects.

```json 
{
   "Version": "2012-10-17",
   "Statement": [
      {
         "Sid": "Example permissions",
         "Effect": "Allow",
         "Principal": {
            "AWS": "arn:aws:iam::AccountB-ID:root"
         },
         "Action": [
            "s3:GetLifecycleConfiguration",
            "s3:ListBucket"
         ],
         "Resource": [
            "arn:aws:s3:::amzn-s3-demo-bucket"
         ]
      }
   ]
}
```
we donto have permission to create multiple accounts. so we were unable to create a cross account bucket policy.
## [Reference-link](https://docs.aws.amazon.com/AmazonS3/latest/userguide/example-walkthroughs-managing-access-example2.html)

---
---
## Create a group and assign a permission set. If limited by access, explain how this is possible with required steps in detail with all policies.
To create a group and assign a permission set in AWS Identity Center, follow these steps:
1. **Go to AWS Management Console**:
   - Sign in to the AWS Management Console.
   - Navigate to the AWS Identity Center service.
2. **Create a Group**:
   - In the AWS Identity Center console, click on "Groups" in the left sidebar.
   - Click on the "Create group" button.
   - Enter a name for the group (e.g., "kushal-group") and click "Create group".
   - After creating the group, you can add users to it by clicking on the group name and then clicking "Add users".
3. **Attach a Permission Set**:
   - In the AWS Identity Center console, click on "Permission sets" in the left sidebar.
   - Click on the "Create permission set" button.
   - Choose a name for the permission set (e.g., "kusu-permission-set") and select the policies you want to attach to it.
   - Click "Create" to create the permission set.
![alt text](./materials/notallowed.png)
I have tried to create a group and attach permission set to it but i was not able to do it because of limited access.

## How does SCPs work?
Service Control Policies (SCPs) are a feature of AWS Organizations that allow administrators to manage permissions across multiple AWS accounts. SCPs are used to define the maximum permissions that can be granted to IAM users and roles within an organization or organizational unit (OU). for example: our coordinator has created a policy for us to add MFA to our account.
- SCPs do not grant permissions; they only limit the permissions that can be granted by IAM policies.
- SCPs are applied at the organization or OU level, and they affect all accounts within that organization or OU.

## Why we need aws OU and Identity center?
In AWS OU help us to manage multiple AWS accounts within an organization. OUs allow us to group accounts based on  units, departments, or any other criteria that make sense for our organization. This helps in applying policies and managing permissions at a higher level.

AWS Identity Center  is a service that provides centralized access management for multiple AWS accounts and applications. It allows us to manage user identities, permissions, and access to resources across the organization. 

## If given a full access to a fresh account how would you plan various roles and permissions?
If given full access to a fresh AWS account, I would plan various roles and permissions as follows:
1. **Create IAM Users**:
    - Create individual IAM users for each team member with unique credentials.
2. **Create IAM Groups**:
    - Create IAM groups based on roles or departments (e.g., Developers, Administrators, etc.).
    - Assign users to releted groups. for eg: (kushal is new devops then i'll add him to devops group)
3. **Define IAM Policies for group**:
    Define specific IAM policies for each group based on their roles and responsibilities

