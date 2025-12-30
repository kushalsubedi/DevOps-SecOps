## WHAT is ECS ?
ECS (Elastic Container Service) is a fully managed container orchestration service provided by AWS. It allows you to run, stop, and manage Docker containers on a cluster of EC2 instances or Fargate without needing to install or operate your own container orchestration software.

## ECS launch types
ECS supports two launch types for running containers:
1. **EC2 Launch Type**: This launch type allows you to run containers on a cluster of EC2 instances that you manage. 

2. **Fargate Launch Type**: This launch type allows you to run containers without managing the underlying EC2 instances. Fargate automatically provisions and manages the compute resources for you, allowing you to focus on building and deploying your applications.

## Q1. Single-Container Deployment (Type: Fargate)
Single Containers are the form of deployment where you define only container in the task definition and run it as a service. In this case, we will use Fargate launch type to deploy a single container application.

TO create an Aws EKS you have to Go to AWS console and search for ECS and then click to create a new cluster.
![alt text](./materials/image.png)
**clusters**: Cluster are the managers of your containers. They are the logical grouping of tasks and services. You can create multiple clusters to manage different applications or environments.

After creating a cluster you have to create a task definition.
**Aws Task Definition**
Task defination are similar to docker compose file. They define how your containers should run, including the container ./materials/image, CPU and memory requirements, networking, and other settings. You can create a task definition using the AWS console or the AWS CLI.

![alt text](./materials/image130.png)
**ECS task life cycle** : In ecs task lifeycle first we create a task definition, then we create a service using that task definition, and finally we run the task using the service. The task can be stopped or restarted as needed.

![alt text](./materials/image-1.png)
![alt text](./materials/image-2.png)
**Creating Task** <br>
While creating a task, you can choose public docker ./materials/images from docker hub or any other docker registery. or you can also include private ECR ./materials/images.  
![alt text](./materials/image-3.png)

**Add your container ./materials/image** 
![alt text](./materials/image-4.png)
**Log Collection**
Enable log collection to CloudWatch
![alt text](./materials/image-5.png)
**Click Create**
![alt text](./materials/image-6.png)
Task Created Succesfully
![alt text](./materials/image-7.png)

**Create Service**
**service**: A service is a task manager that runs and maintains a specified number of instances of a task definition. It ensures that the desired number of tasks are running and can automatically replace failed tasks. You can create a service using the AWS console or the AWS CLI.
![alt text](./materials/image-8.png)

**Select your Task Definition**
After creating a task definition, you can create a service using that task definition.
![alt text](./materials/image-9.png)
Select launch type as Fargate
![alt text](./materials/image-10.png)

Select VPC and Subnet
Make sure you select the correct VPC and Subnet where you want to deploy your service. and also select the security group that allows inbound and outbound traffic.
![alt text](./materials/image-11.png)
After that you can configure the service name, number of tasks, and other settings as per your requirements.
Click Create 
![alt text](./materials/image-12.png)

Service is being created
![alt text](./materials/image-13.png)
After few minutes Service is created
![alt text](./materials/image-14.png)
Running python application
![alt text](./materials/image-15.png)

At first i was unable to run the node application because it was lacking direct facing routes and othre routes were dependent upon the databases. so i added my manual route to check the application status and it successfully ran the application.
![alt text](./materials/image-16.png)

Here what i did to resolve the issue:
- First i delete my previous service
- Then i created a new service with the same task definition
![alt text](./materials/image-17.png)
- then i added a new service on my group b vpc, on their 3 public subnets 
![alt text](./materials/image-18.png)
I also make sure that my security group have required inbound and outbound rules
![alt text](./materials/image-19.png)
And finally my application is running succesfully. 

## Q2. Single-Container Deployment (Type: EC2 / EC2 Spot)

**Create Task Definition for frontend**
let's create a task definition for frontend application. that will be used to deploy the frontend application on ECS. (EC2)
![alt text](./materials/image-20.png)

- Select EC2 launch type
![alt text](./materials/image-21.png)
- **Select bridge network mode** As we were asked to use bridge mode for frontend application.
![alt text](./materials/image-22.png)

- **select Frontend ./materials/image**:
![alt text](./materials/image-23.png)
## **Creating lunch template and ASG**
To create a launch tempelate follow given steps:
1. Open the Amazon EC2 console.
2. search for Launch Templates in the search bar. and choose EC2 Launch Templates.
3. Create a new launch template.
![alt text](./materials/image-25.png)
4. Enter a name for the launch template.
![alt text](./materials/image-26.png)
Fillup the required fields like AMI, instance type, key pair, security group, etc.
![alt text](./materials/image-27.png)

Select VPC , SUbnet and Security Group
![alt text](./materials/image-28.png)
**Dont forget to select AMI like me**
![alt text](./materials/image-29.png)

## Create Auto Scaling Group (ASG)
1. Open the Amazon EC2 console.
2. Search for Auto Scaling Groups in the search bar and choose Auto Scaling Groups. and click on create Auto Scaling Group.
![alt text](./materials/image-30.png)
3. Select the launch template you created earlier.
![alt text](./materials/image-31.png)
4. Configure Network and Subnet, Select the VPC and Subnet where you want to deploy your service.
![alt text](./materials/image-32.png) 
5. I let this page to be default. 
![alt text](./materials/image-33.png)
6. Configure the desired capacity, minimum and maximum instances as per your requirements.
![alt text](./materials/image-34.png)
7. Configure the scaling policies if needed.

8. Review the settings and click Create Auto Scaling Group.

![alt text](./materials/image-36.png)

- **Now the next thing is to create a capacity provider**:
To create a capacity provider, follow these steps:
To create a capacity provider for the cluster (Amazon ECS console)
1. Open the console at https://console.aws.amazon.com/ecs/v2.

2. In the navigation pane, choose Clusters.

3. On the Clusters page, choose the cluster.

4. On the Cluster : name page, choose Infrastructure, and then choose Create.

5. On the Create capacity providers page, configure the following options.

6. Under Basic details, for Capacity provider name, enter a unique capacity provider name.

7. For Auto scaling group, choose the auto scaling group that you chave created

Choose Create.

![alt text](./materials/image-24.png)

8. Choose auto scaling group that you created earlier.

![alt text](./materials/image-36.png)

9. You can see the capacity provider created successfully. and it is listed in the infrastructure tab of the cluster.

![alt text](./materials/image-37.png)

## Now Add the service to the cluster
![alt text](./materials/image-38.png)
**choose the capacity provider you created earlier**
![alt text](./materials/image-39.png)

**It is being created and still in progress from last 13 minutes Because i Have missed some important steps so i have include them below.**

I have done wrong in my processes i didnot select the correct AMI for ECS so i have to reconfigure the launch tempelate and ASG, and i have also forget to mention that we need to attach role to our instance to execute task and task execution roles. I have mentioned those steps below. 
however the steps to create launch tempelate and ASG is same as above.

## Create ECS Role for EC2 Instance 
To create an ECS role for EC2 instance, follow these steps:
1. Open the Iam console at https://console.aws.amazon.com/iam/.
2. In the navigation pane, choose Roles.
3. Create role, Choode Aws service and select EC2 as use case.
![alt text](./materials/image100.png)
4. Select the policy named `AmazonEC2ContainerServiceforEC2Role` and click Next.
5. Enter a name for the role, such as `kushal-ecs-role`, and click Create role.

## Create ECS Task execution role
To create an ECS task execution role, follow these steps:
- GO to Iam console 
- ![alt text](./materials/image101.png)
- Attach task execution policy for ECS 
![alt text](./materials/image102.png)
- save the role with name `kushal-ecs-taskexe-role` 
![alt text](./materials/image103.png)

## __**NOTE**__ T -----> [Re configuring Launch tempelate]
While creating Tempelate make sure you have selected the correct AMI, `ECS-Optimized Amazon Linux 2 AMI (arm64)`, otherwise you will face issues while running the task. it is because by default no ECS agent is installed on the instance. else you will have to attach user data script to install ECS agent on the instance. 
Also make sure you have add user data script to make sure your Cluster name is set correctly. 
```bash
#!/bin/bash
echo ECS_CLUSTER=kushal-ko-cluster >> /etc/ecs/ecs.config
echo ECS_ENABLE_TASK_IAM_ROLE=true >> /etc/ecs/ecs.config
```

I tried to run user data to install ECS agent on the instance but it was not working for me. so i had to use the ECS optimized AMI to make sure ECS agent is installed on the instance.

## The correct way to make the tempelate is to use the ECS optimized AMI
select the correct AMI by AWS publisher while choosing the AMI ![alt text](./materials/image105.png)

The second one was working for me.
![alt text](./materials/image106.png)
<br> <br>
On advance network setting, select auto assign public IP to the instance, so that you can access the application from the internet.


on advance setting. Select the ECS_role, the role is Task role that you created earlier for the EC2 instance.
![alt text](./materials/image107.png)

And finally make sure to write your user's data script to set the cluster name and enable task IAM role.
```bash
#!/bin/bash
echo ECS_CLUSTER=kushal-ko-cluster >> /etc/ecs/ecs.config
```


Only writing the cluster name is enough to make sure the instance is registered to the cluster.

Change the tempelate that you have selected before while creating ASG with the updated one.
## Task defination
After we did everything correctly we can create a task defination for frontend application.

- Go to ECS cluster we have already created in Q1. 
- Create a new task defination for frontend application.
![alt text](./materials/image108.png) 

While creating task defination make sure to calculate vCPU and memory requirements for the frontend application. our Ec2 instance is t2.micro which has 1 vCPU and 1 GB memory. so we can use 512 MB memory and 0.25 vCPU for the frontend application. if we give all the resources to the frontend application then it will not be able to run on the t2.micro instance. because the task also needs some resources to run the ECS agent and other processes.

And follow the steps to add your container ./materials/image, port mapping, and other settings as per your requirements. since our frontend task have requirements of EC2 and bridge network mode, we will select EC2 launch type and bridge network mode.
![alt text](./materials/image109.png)
## Service Defination
Finally we can create the service using this task defination to run our application using EC2 launch type.
![alt text](./materials/image1010.png)
The most important thing here is selecting the capacity provider that we created earlier.
Now lunch your service and wait for it to be created.
![alt text](./materials/image111.png)
We can see that our task is running successfully on the EC2 instance.
Now check the browser to see if the application is running.
before that make sure that you have include required ports in security group to allow inbound traffic. since i have already added those i'll check the application in the browser.
![alt text](./materials/image112.png)

Finally after all those steps we can see that our frontend application is running successfully on the EC2 instance using ECS service.
also we can check the application by doing ssh into the EC2 instance and checking the containers.
![alt text](./materials/image113.png)


## Q3. Multi-Container Deployment (Type: EC2/EC2 Spot) (Bridge) (1 frontend, 1 backend)
To create a multi-container deployment using ECS, we will create a task definition with multiple containers and then create an ECS service to deploy the task definition. Here are the steps to follow. 

We have already done mmost of our job in Q2, we donot have to go through all the steps. we can simply create new task defination with 2 containers and run the task with the help of service. 

let's define our task definition with 2 containers, one for frontend and one for backend.

**steps**
- let's increase our CPU and memory requirements for the task to run both frontend and backend containers.
- Go to ECS cluster we have already created in Q2.
- Create a new task definition for multi-container deployment.
- update CPU and memory to 1GB both since i have used t3.medium instance so it is enough to run both containers.
![alt text](./materials/image114.png)
**Container1 defination**
![alt text](./materials/image115.png)
**Container2 defination**
![alt text](./materials/image116.png)
**Add env variables**
![alt text](./materials/image117.png)
**After task defination**
![alt text](./materials/image118.png)

## Creating multi-container service and running the tsak
- Create a service defination and select the task definition we created earlier. and start the service.
![alt text](./materials/image119.png)
- After few second our both task are running 
![alt text](./materials/image120.png)
Check the application by docker ps command
![alt text](./materials/image121.png) 
**Ther are no ports exposed because i selected AWSVPC network mode for the task.** 
__after updating the task with bridge mode.__
![alt text](./materials/image122.png)

**NOTE** Container port are only available when you select bridge network mode. if you select AWSVPC network mode then you have to use the host port to access the application.
Also with AWSVPC network mode, each task gets its own elastic network interface (ENI) and a private IP address, which allows for better isolation and security.

![alt text](./materials/image123.png)

**With Bridge mode**
![alt text](./materials/image124.png)


## Q4. Task Placement Strategy
A task placement strategy is an algorithm for selecting instances for task placement or tasks for termination. When a task that uses the EC2 launch type is launched
Amazon ECS must determine where to place the task based on the requirements specified in the task definition, such as CPU and memory. Similarly, when you scale down the task count, Amazon ECS must determine which tasks to terminate. 
**Task placement strategy types**:
- **binpack**: It places tasks based on the least available amount of CPU or memory. This strategy is useful for packing tasks onto instances to make the best use of available resources.
- **random**: It places tasks randomly across the available instances. random placement strategy is Useful when you want to distribute tasks regardless of resource utilization. across the available instances.
- **spread**: It places tasks evenly across the specified attribute, such as Availability Zone or instance ID. Spread placement strategy is used to ensure that tasks are distributed equally among all instances in the cluster.

- **Custom**– to customize how tasks are placed by creating custom task placement strategies using Spread and/or BinPack task placement strategy types.

## Using Aws cli docker command to exec into the container running on ECS
To exec into a container running on ECS using the AWS CLI, you can use the `aws ecs execute-command` command. This command allows you to run commands in a container that is part of an ECS task. Here are the steps to do this:
1. **Ensure that the ECS Exec feature is enabled** for your ECS service. You can do this by setting the `enableExecuteCommand` parameter to `true` when creating or updating your service.
2. **Install the AWS CLI** 
3. **Use the following command to exec into the container**:
```bash
aws ecs execute-command \
    --cluster <cluster_name> \
    --task <task_id> \
    --container <container_name> \
    --interactive \
    --command "/bin/sh"
```

to use the command first  you need to set role for the ECS task execution role to allow the `ecs:ExecuteCommand` action. You can do this by attaching the `AmazonECSTaskExecutionRolePolicy` policy to your task execution role.
![alt text](./materials/image125.png)
Add the policy 
![alt text](./materials/image126.png)
- GO and save the role and edit the role and add inline policy for ssm 
![alt text](./materials/image127.png)

NOw we need to attach this role in ourtask defination. 
![alt text](./materials/image128.png)

![alt text](./materials/image129.png)
AND perform Force new deployment to apply the changes.
after some time you can exec into the container using the command mentioned above.

It may require to stop the task and start it again to apply the changes.

I need to enable the ECS Exec feature in the service to exec into the container.
```bash
❯ aws ecs update-service \
  --cluster "kushal-ko-cluster" \
  --service "kushal-multi-container-service-y53qrz8f" \
  --enable-execute-command \
  --region us-east-1
```
![alt text](./materials/133.png)


![alt text](./materials/image132.png)

```bash
❯  aws ecs execute-command \
--cluster kushal-ko-cluster \
--task 89a07b9742794005960aab91f3c17394 \
--interactive \
--container frontend-kushal \
--command "/bin/sh"

```


## Architectural Diagram
![alt text](./materials/image131.png)