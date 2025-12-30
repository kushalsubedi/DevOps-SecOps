## Q1 Create two terraform projects with different backends:
- Launch an EC2 instance
- Launch an S3 bucket. Using terraform_remote_state, get the arn of the EC2 instance from another project and add a policy in S3 bucket such that only that particular EC2 instance can write files to that bucket.

---
# ref[](terraform-repo/)
To achive this, I have created two seperate terraform files for EC2 and S3 bucket. The EC2 instance is created in one project and the S3 bucket in another. The S3 bucket uses `terraform_remote_state` to reference the EC2 instance's ARN from the first project.
### Project Structur
![alt text](./materials/project-structure.png)
I have utilize my previous modular terraform code to create the EC2 instance and S3 bucket. But they have diffrent backends. 
### Ec2 instance:
```terraform


---------------------------- ec2.tf ----------------------------

terraform {
  backend "s3" {
    bucket = "kushal-tf-backend"
    key    = "ec2/terraform.tfstate"
    region = "us-east-1"
  }
}

provider "aws" {
  region = "us-east-1"
}


# IAM Role for EC2
resource "aws_iam_role" "ec2_role" {
  name = "ec2-s3-writer-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Effect = "Allow",
      Principal = {
        Service = "ec2.amazonaws.com"
      },
      Action = "sts:AssumeRole"
    }]
  })
}

# IAM Policy allowing PutObject to the S3 bucket
resource "aws_iam_role_policy" "allow_s3_put" {
  name = "AllowS3PutObject"
  role = aws_iam_role.ec2_role.id

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Effect = "Allow",
      Action = ["s3:PutObject"],
      Resource = "arn:aws:s3:::kushal-ec2-write-only-bucket"
    }]
  })
}

# Instance Profile to attach role to EC2
resource "aws_iam_instance_profile" "ec2_profile" {
  name = "ec2-s3-writer-profile"
  role = aws_iam_role.ec2_role.name
}

module "ec2" {
  source         = "./modules/ec2"
  instance_name  = "kushal-ec2"
  iam_instance_profile = aws_iam_instance_profile.ec2_profile.name

}

output "instance_arn" {
  value = module.ec2.instance_arn
}
output "ec2_role_arn" {
  value = aws_iam_role.ec2_role.arn
}
```
In this Code:
- Backend is set to S3 for storing the state file. "ec2/terraform.tfstate" is the key for the state file.
- An IAM role is created for the EC2 instance with a policy that allows it to write to the S3 bucket.
- An instance profile is created to attach the IAM role to the EC2 instance.
- The EC2 instance is created using a module that I have previously defined, which includes the necessary configurations for launching an EC2 instance.
- The ARN of the EC2 instance is outputted for use in the S3 bucket project.

### S3 bucket:
```terraform
---------------------------- s3.tf ----------------------------
terraform {
  backend "s3" {
    bucket = "kushal-tf-backend"
    key    = "s3/terraform.tfstate"
    region = "us-east-1"
  }
}

provider "aws" {
  region = "us-east-1"
}

data "terraform_remote_state" "ec2" {
  backend = "s3"
  config = {
    bucket = "kushal-tf-backend"
    key    = "ec2/terraform.tfstate"
    region = "us-east-1"
  }
}

module "s3" {
  source        = "./modules/s3"
  bucket_name   = "kushal-ec2-write-only-bucket"
  creator_name  = "kushalsubedi"
  ec2_role_arn    = data.terraform_remote_state.ec2.outputs.ec2_role_arn

}

resource "aws_s3_bucket_policy" "allow_ec2_put" {
  bucket = module.s3.bucket_name

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Sid       = "AllowPutFromEC2Role",
        Effect    = "Allow",
        Principal = {
          AWS = data.terraform_remote_state.ec2.outputs.ec2_role_arn
        },
        Action    = [
          "s3:PutObject"
        ],
        Resource  = "${module.s3.bucket_arn}/*"
      }
    ]
  })
}


```

We have to create IAM role for EC2 instance in the first project and then use that role in the S3 bucket project.

![alt text](./materials/role.png)
Attaching the Created IAM role to the EC2 instance allows it to assume the role and perform actions defined in the policy attached to that role. In this case, the role allows the EC2 instance to write files to the S3 bucket.
![alt text](./materials/attach.png)
and we have to create a bucket policy in the S3 bucket project to allow the EC2 instance to write files to the S3 bucket.

![alt text](./materials/bucetpolicy.png)


```mermaid
graph TD;
    A[EC2 Instance] -->|IAM Role| B[IAM Role for EC2];
    B -->|Allows PutObject| C[S3 Bucket];
    C -->|Bucket Policy| D[Allow EC2 to write to S3];
```


In this Code:
- Backend is set to S3 for storing the state file. "s3/terraform.tfstate" is the key for the state file.
- The `terraform_remote_state` data source is used to fetch the ARN of the EC2 instance's IAM role from the first project.
- An S3 bucket is created using a module that I have previously defined, which includes the necessary configurations for launching an S3 bucket.
- A bucket policy is applied to allow only the EC2 instance (via its IAM role) to write files to the S3 bucket.
- The ARN of the S3 bucket is outputted for reference.

To run the project I have created a `Makefile` to automate the process of initializing, planning, and applying the Terraform configurations for both projects.
![alt text](./materials/makefile.png)

### Running the terraform projects:
```bash
make init-ec2
```
to initialize the EC2 project, then
```bash
make plan-ec2
```
![alt text](./materials/planec2.png)
to plan the EC2 project, and finally
```bash
make apply-ec2
```
![alt text](./materials/applyec2.png)
![alt text](./materials/apply.png)

### After applying EC2 follow the same steps for S3:
```bash
make init-s3
```
to initialize the S3 project, then
```bash
make plan-s3
```
and apply the S3 project:
```bash
make apply-s3
```
![alt text](./materials/applys3.png)

we can see both EC2 and S3 bucket are created successfully.
### Checking the resources in AWS console
**EC2 instance in AWS console**
![alt text](./materials/Ec2console.png)

**S3 bucket in AWS console**

![alt text](./materials/S3console.png)

### Checking the PutObject permission in S3 bucket
To verify that copy the EC2 instance ip and SSH into the instance:
```bash
ssh -i "kushal.pem Ec2-user@<EC2_INSTANCE_IP>"
```
![alt text](./materials/putobject.png)
we can see that we can write files to the S3 bucket from the EC2 instance.
![alt text](./materials/uploaded.png)
### performing getObject from S3 bucket:
![alt text](./materials/unauthorized.png)
We can clearly see that we cannot perform `getObject` from the S3 bucket as the policy only allows `PutObject` from the EC2 instance.

## Q2 Github actions workflow:
### [The Terraform Repo with Workflow](./terraform/)

### The REPO (https://github.com/kushalsubedi/Terraform-basic)
## Pipeline: 

### pipeline Setup 
```config
 .
└──  workflows
    ├──  ci.yaml
    ├──  deploy.yaml
    └──  release.yaml
```
![alt text](./materials/pipeline.png)

**ci.yaml**: this workflow was set to trigger on pr to main branch from feature branch. The main job of this pieline is to run pre checks and tests on the code. It will run the `terraform fmt`, `terraform validate` and `terraform plan` commands to ensure that the code is properly formatted, valid, and that there are no changes to be applied.
![alt text](./materials/tfplan-comment.png)
The plan will be commented on the PR to inform the user about the changes that will be applied if the PR is merged.
since in this pr only ec2 instance had the changes, so only the ec2 plan is shown in the comment.
```json
Terraform used the selected providers to generate the following execution
plan. Resource actions are indicated with the following symbols:
+   create

Terraform will perform the following actions:

  # aws_iam_instance_profile.ec2_profile will be created
+   resource "aws_iam_instance_profile" "ec2_profile" {
+       arn         = (known after apply)
+       create_date = (known after apply)
+       id          = (known after apply)
+       name        = "ec2-s3-writer-profile"
+       name_prefix = (known after apply)
+       path        = "/"
+       role        = "ec2-s3-writer-role"
+       tags_all    = (known after apply)
+       unique_id   = (known after apply)
    }

  # aws_iam_role.ec2_role will be created
+   resource "aws_iam_role" "ec2_role" {
+       arn                   = (known after apply)
+       assume_role_policy    = jsonencode(
            {
+               Statement = [
+                   {
+                       Action    = "sts:AssumeRole"
+                       Effect    = "Allow"
+                       Principal = {
+                           Service = "ec2.amazonaws.com"
                        }
                    },
                ]
+               Version   = "2012-10-17"
            }
        )
+       create_date           = (known after apply)
+       force_detach_policies = false
+       id                    = (known after apply)
+       managed_policy_arns   = (known after apply)
+       max_session_duration  = 3600
+       name                  = "ec2-s3-writer-role"
+       name_prefix           = (known after apply)
+       path                  = "/"
+       tags_all              = (known after apply)
+       unique_id             = (known after apply)

+       inline_policy {
+           name   = (known after apply)
+           policy = (known after apply)
        }
    }

  # aws_iam_role_policy.allow_s3_put will be created
+   resource "aws_iam_role_policy" "allow_s3_put" {
+       id          = (known after apply)
+       name        = "AllowS3PutObject"
+       name_prefix = (known after apply)
+       policy      = jsonencode(
            {
+               Statement = [
+                   {
+                       Action   = [
+                           "s3:PutObject",
                        ]
+                       Effect   = "Allow"
+                       Resource = "arn:aws:s3:::kushal-ec2-write-only-bucket"
                    },
                ]
+               Version   = "2012-10-17"
            }
        )
+       role        = (known after apply)
    }

  # module.ec2.aws_instance.ec2 will be created
+   resource "aws_instance" "ec2" {
+       ami                                  = "ami-05ffe3c48a9991133"
+       arn                                  = (known after apply)
+       associate_public_ip_address          = true
+       availability_zone                    = "us-east-1a"
+       disable_api_stop                     = (known after apply)
+       disable_api_termination              = (known after apply)
+       ebs_optimized                        = (known after apply)
+       enable_primary_ipv6                  = (known after apply)
+       get_password_data                    = false
+       host_id                              = (known after apply)
+       host_resource_group_arn              = (known after apply)
+       iam_instance_profile                 = "ec2-s3-writer-profile"
+       id                                   = (known after apply)
+       instance_initiated_shutdown_behavior = (known after apply)
+       instance_lifecycle                   = (known after apply)
+       instance_state                       = (known after apply)
+       instance_type                        = "t2.micro"
+       ipv6_address_count                   = (known after apply)
+       ipv6_addresses                       = (known after apply)
+       key_name                             = "kushal"
+       monitoring                           = (known after apply)
+       outpost_arn                          = (known after apply)
+       password_data                        = (known after apply)
+       placement_group                      = (known after apply)
+       placement_partition_number           = (known after apply)
+       primary_network_interface_id         = (known after apply)
+       private_dns                          = (known after apply)
+       private_ip                           = (known after apply)
+       public_dns                           = (known after apply)
+       public_ip                            = (known after apply)
+       region                               = "us-east-1"
+       secondary_private_ips                = (known after apply)
+       security_groups                      = (known after apply)
+       source_dest_check                    = true
+       spot_instance_request_id             = (known after apply)
+       subnet_id                            = "subnet-08d47f32b9526825b"
+       tags                                 = {
+           "Creator" = "kushalsubedi"
+           "Name"    = "kushal-ec2"
        }
+       tags_all                             = {
+           "Creator" = "kushalsubedi"
+           "Name"    = "kushal-ec2"
        }
+       tenancy                              = (known after apply)
+       user_data                            = <<-EOT
            #!/bin/bash
            yum update -y
            yum install -y httpd
            systemctl start httpd
            systemctl enable httpd
            echo "This is KUSHAL" > /var/www/html/index.html
        EOT
+       user_data_base64                     = (known after apply)
+       user_data_replace_on_change          = false
+       vpc_security_group_ids               = [
+           "sg-00db2ef17f910dcd3",
        ]

+       capacity_reservation_specification {
+           capacity_reservation_preference = (known after apply)

+           capacity_reservation_target {
+               capacity_reservation_id                 = (known after apply)
+               capacity_reservation_resource_group_arn = (known after apply)
            }
        }

+       cpu_options {
+           amd_sev_snp      = (known after apply)
+           core_count       = (known after apply)
+           threads_per_core = (known after apply)
        }

+       ebs_block_device {
+           delete_on_termination = (known after apply)
+           device_name           = (known after apply)
+           encrypted             = (known after apply)
+           iops                  = (known after apply)
+           kms_key_id            = (known after apply)
+           snapshot_id           = (known after apply)
+           tags                  = (known after apply)
+           tags_all              = (known after apply)
+           throughput            = (known after apply)
+           volume_id             = (known after apply)
+           volume_size           = (known after apply)
+           volume_type           = (known after apply)
        }

+       enclave_options {
+           enabled = (known after apply)
        }

+       ephemeral_block_device {
+           device_name  = (known after apply)
+           no_device    = (known after apply)
+           virtual_name = (known after apply)
        }

+       instance_market_options {
+           market_type = (known after apply)

+           spot_options {
+               instance_interruption_behavior = (known after apply)
+               max_price                      = (known after apply)
+               spot_instance_type             = (known after apply)
+               valid_until                    = (known after apply)
            }
        }

+       maintenance_options {
+           auto_recovery = (known after apply)
        }

+       metadata_options {
+           http_endpoint               = (known after apply)
+           http_protocol_ipv6          = (known after apply)
+           http_put_response_hop_limit = (known after apply)
+           http_tokens                 = (known after apply)
+           instance_metadata_tags      = (known after apply)
        }

+       network_interface {
+           delete_on_termination = (known after apply)
+           device_index          = (known after apply)
+           network_card_index    = (known after apply)
+           network_interface_id  = (known after apply)
        }

+       private_dns_name_options {
+           enable_resource_name_dns_a_record    = (known after apply)
+           enable_resource_name_dns_aaaa_record = (known after apply)
+           hostname_type                        = (known after apply)
        }

+       root_block_device {
+           delete_on_termination = (known after apply)
+           device_name           = (known after apply)
+           encrypted             = (known after apply)
+           iops                  = (known after apply)
+           kms_key_id            = (known after apply)
+           tags                  = (known after apply)
+           tags_all              = (known after apply)
+           throughput            = (known after apply)
+           volume_id             = (known after apply)
+           volume_size           = (known after apply)
+           volume_type           = (known after apply)
        }
    }

Plan: 4 to add, 0 to change, 0 to destroy.
```
In this pipeline i have removed the TFSEC security check because i hit the free limit for TFSEC and it was not working. So i have removed it for now. 
TFSEC is a static analysis tool for security checks in Terraform code. It can be added back later when the free limit is reset. 
![alt text](./materials/commented-tfsec.png)


The CI pipeline will also create a artifact of the respective module that can be used to test, with commit hash and the module name.
![alt text](./materials/build-dev.png)
with the help of following code:
```yaml
      - name: Tag module with short commit hash
        env:
          BRANCH_NAME: ${{ github.head_ref }}
          GIT_TOKEN: ${{ secrets.GH_PAT }}
        run: |
          set -e
          MODULE=${{ matrix.module }}
          echo "Tagging $MODULE module with commit hash"
          cd modules/$MODULE
          git config user.name "github-actions"
          git config user.email "actions@github.com"
          COMMIT_HASH=$(git rev-parse --short HEAD)
          TAG="${MODULE}-${COMMIT_HASH}"
          git tag "$TAG"
          echo "version=$TAG" >> $GITHUB_OUTPUT
          echo "VERSION=$TAG" >> $GITHUB_ENV
```
![alt text](./materials/artifact-in-repo.png)

## The release pipeline 
The release.yaml is responsible for creating a release in the repository. It will trigger on push to main branch and create a release with the semantic versioning based upon the branch name.

```yml

  release-ec2:
    runs-on: ubuntu-latest
    needs: detect-changes
    if: needs.detect-changes.outputs.ec2 == 'true'
    steps:
      - uses: actions/checkout@v4
        with:
          fetch-depth: 0

      - uses: actions/setup-node@v4
        with:
          node-version: '20'

      - name: Install dependencies
        run: |
          sudo apt-get update && sudo apt-get install -y jq zip
          npm install semver

      - name: Release EC2 module
        env:
          GITHUB_TOKEN: ${{ secrets.GH_PAT }}
          REPO: ${{ github.repository }}
        run: |
          MERGED_BRANCH=$(git log -1 --pretty=%B | grep -oE 'Merge pull request #[0-9]+ from .+/(.+)' | cut -d/ -f2-)
          echo "Merged branch: $MERGED_BRANCH"

          if [[ "$MERGED_BRANCH" == feature/* ]]; then
            BUMP_TYPE="minor"
          elif [[ "$MERGED_BRANCH" == fix/* ]]; then
            BUMP_TYPE="patch"
          elif [[ "$MERGED_BRANCH" == breaking/* ]]; then
            BUMP_TYPE="major"
          else
            BUMP_TYPE="patch"
          fi

          MODULE=ec2
          echo "Releasing $MODULE module with bump type: $BUMP_TYPE"
          cd modules/$MODULE
          CURRENT=$(jq -r .version package.json)

          NEXT=$(npx semver "$CURRENT" -i "$BUMP_TYPE")
          echo "Next version: $NEXT"

          jq ".version = \"$NEXT\"" package.json > tmp && mv tmp package.json

          git config user.name "github-actions"
          git config user.email "actions@github.com"
          git commit -am "chore($MODULE): release v$NEXT"
          git tag "${MODULE}-v$NEXT"

          git remote set-url origin https://x-access-token:${GITHUB_TOKEN}@github.com/${REPO}
          git pull origin HEAD
          git push origin HEAD
          git push origin "${MODULE}-v$NEXT"

          echo "TAG_NAME=${MODULE}-v${NEXT}" >> $GITHUB_ENV
          echo "RELEASE_VERSION=${NEXT}" >> $GITHUB_ENV
          cd ../..
```
For now i have created 2 seperate jobs based upon the changes in the module which will be checked by drondy path filter. and will trigger the release job for respective module. 

**problem fased**: I have used matrix strategy to run the same job for both ec2 and s3 modules. But I came to the git merge conflict issue in the release job when their are changes in both modules at the same time. So i have to create 2 seperate jobs for each module i'll look for this issue later and try to fix it using matrix strategy.

### The release in the github release page.

![alt text](./materials/ec2-release.png)
![alt text](./materials/s3-release.png)
We can see that the release is created with the respective module name and version. The release also include the artifact of the module that can be used to test the module.

### The deploy pipeline 
The deploy.yaml is responsible for deploying the module to the respective environment. It will trigger on push to main branch and will deploy the module to the respective environment based upon the branch name.
![alt text](./materials/workflow-dispatch.png)
Here we can see that the deploy pipeline can be triggered with workflow dispatch. and we can select the module to deploy and the the version to deploy.
### Deploying the ec2 module:
![alt text](./materials/apply-ec21.png)
![alt text](./materials/apply-ec22.png)
with this approach we can deploy any version of module and it is also easy for future rollbacks. 

## Finding while deploying:
- Since while creating release i have attached the artifact to the release only, due to this i was unable to deploy directly with artifact and i have to use `gh` api to locate the artifact and download it using gh cli commands.

```yml
      - name: Download module release zip from GitHub
        env:
          GH_TOKEN: ${{ secrets.GITHUB_TOKEN }}
        run: |
          echo "Downloading $ARTIFACT_NAME from release..."

          RELEASE_ID=$(gh api repos/${{ github.repository }}/releases/tags/${MODULE}-${VERSION} --jq .id)
          ASSET_ID=$(gh api repos/${{ github.repository }}/releases/${RELEASE_ID}/assets --jq ".[] | select(.name == \"${ARTIFACT_NAME}\") | .id")

          gh api \
            -H "Accept: application/octet-stream" \
            /repos/${{ github.repository }}/releases/assets/${ASSET_ID} > $ARTIFACT_NAME

          mkdir -p artifact
          mv $ARTIFACT_NAME artifact/
```


### What better can be done?
- I can use the matrix strategy to run the same job for both ec2 and s3
- We can use s3 to store the artifacts of the module and use it in the deploy pipeline.
- We can use the same approach to deploy the module to different environments like dev, staging, and production.
