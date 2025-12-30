## [Code Folder](terraform)



## Terraform Module 
Terraform modules are reusable blocks of Terraform configuration that can be called multiple times, allowing for better organization and management of infrastructure code. They can be used to encapsulate resources, variables, and outputs, making it easier to maintain and share configurations.

## Dividing ec2 and s3 modules 
To divide the EC2 and S3 modules, we can create two separate directories: `ec2` and `s3`inside `module`directory.  Each directory will contain its own `main.tf`, `variables.tf`, and `outputs.tf` files. This separation allows for better modularity and reusability of the code.
**main.tf** : This file contains the resource definitions for the module.
**variables.tf** : This file defines the input variables for the module.
**outputs.tf** : This file defines the outputs of the module.

example of ec2 
**main.tf**:
![alt text](./materials/ec2main.png) 
**variables.tf**:
![alt text](./materials/variable.png)
**outputs.tf**:
![alt text](./materials/output.png)

**using that module in main.tf**

![alt text](./materials/mainttfff.png)
## Creating diffrent workspaces
Workspaces in Terraform allow us to manage different environments (like development, staging, production) within the same configuration. Each workspace has its own state file, enabling us to work on multiple environments without interference.

## Showing workspace
![](./materials/1.png)
using the command `terraform workspace list` we can see the current workspaces available in our terraform configuration. The default workspace is `default`, and we can create new workspaces using the command `terraform workspace new <workspace_name>`.
## initialing the module
![](./materials/2.png)
## Creating Prod workspace
![](./materials/3.png)
## selecting the workspace
![](./materials/4.png)
## Planning the terraform in dev workspace
![](./materials/5.png)
## Applying in prod workspace
![alt text](./materials/prod.png)
![alt text](./materials/console.png)
## After applying it creates `terraform.tfstate.d`
![](./materials/6.png)
## Applying the terraform in dev workspace
![](./materials/7.png)
![](./materials/8.png)
![](./materials/9.png)

## Using environment variables
![alt text](./materials/environment.png)
![alt text](./materials/maintf.png)

## using locals.tf file for environment variables
Locals in Terraform are used to define local variables that can be reused within a module. They help to avoid repetition and make the code cleaner. In this case, i have define the environment variables in a `locals.tf` file and reference them in the `main.tf` file.
![alt text](./materials/localtf.png)

## Workspace specific naming in resources 
I have used workspace name as suffix in the resource names to ensure that resources are unique across different workspaces. This prevents conflicts and allows for better organization of resources.

## Destroying the resources i have created
![alt text](./materials/destroy.png)
![alt text](./materials/renamed.png)