## 1. Why is subnetting necessary in large VPCs? Explain using a scenario where you have applications with public APIs, internal databases, and backend services.

subnetting is necessary in large VPCs to efficiently manage IP address allocation, enhance security, and optimize network performance. In a scenario with applications that have public APIs, internal databases, and backend services, subnetting allows for:


1.**Segmentation**: Different subnets can be created for public APIs, internal databases, and backend services. This segmentation helps in isolating traffic, improving security, and managing resources more effectively.
 
2.**Security**: By placing public APIs in a public subnet and internal databases in a private subnet, you can control access to sensitive data. Public subnets can have security groups that allow traffic from the internet, while private subnets can restrict access to only internal services. 

3.**Scalability**: Subnetting allows for better scalability by enabling the addition of more subnets as the application grows. Each subnet can be designed to accommodate a specific number of hosts, ensuring that resources are utilized efficiently.


Beside above reasons, I'll create a VPC with multiple subnets, I will create private subnet for internal api and public subnets to host public facing api and load balancers. I'll set NAT gateway to allow private subnet to access internet for updates and patches.

## 2.  Compare Public Subnets, Private Subnets. At least 4 points each. Include real-world AWS services (e.g., EC2, RDS) that fit each.

| **Public Subnets** | **Private Subnets** |
|--------------------|---------------------|
| Subnets that can directly communicate with the internet through an Internet Gateway (IGW). |  Subnets that do not have direct access to the internet and require a NAT Gateway or NAT Instance for outbound internet access. |
|  Typically used for resources that need to be accessible from the internet, such as web servers, load balancers, and public APIs. |  Used for resources that should not be directly accessible from the internet, such as databases, application servers, and backend services. |
|  Commonly used with services like Amazon EC2 for hosting frontend web application and Elastic Load Balancing for distributing incoming traffic. |  Commonly used with services like Amazon RDS (Relational Database Service) for private databases, Amazon EC2 for backend application servers, and AWS Lambda for backend processing that does not require direct internet access. |
|  Security groups and network ACLs can be configured to allow inbound traffic from the internet, but outbound traffic is also allowed. |  Security groups and network ACLs can be configured to restrict inbound traffic.


## 3. Multiple VPC & On-Premises Connectivity. Out of these components (AWS Direct Connect, AWS Transit Gateway, AWS Site-to-Site VPN, AWS Client VPN), pick one for:

    -   Connecting 10+ VPCs

    -   Connecting on-premises to AWS

**Aws Direct Connect**: It is tipically used for connecting on-premises data centers to AWS, providing a dedicated network connection that can reduce latency and increase bandwidth.
**AWS Transit Gateway**: It is typically used for connecting multiple VPCs together. It acts as a hub that allows communication between VPCs and simplifies network management by reducing the number of peering connections required.
![alt text](./materials/transit.png)

**AWS Site-to-Site VPN**: It is typically used for connecting on-premises networks to AWS over an encrypted VPN connection, providing secure communication between the two environments.

**AWS Client VPN**: It is typically used for providing secure remote access to AWS resources for individual users, allowing them to connect to AWS services from anywhere with an internet connection.


Out of these components, I would choose **AWS Transit Gateway** for connecting 10+ VPCs, as it simplifies the management of multiple VPC connections and allows for efficient routing between them. For connecting on-premises to AWS, I would choose **AWS Direct Connect**, as it provides a dedicated and reliable connection that can handle high bandwidth requirements and reduce latency.


## 4. Build a VPC with CLI
    Create a S3 Endpoint and appropriate route for it.

    Create a VPC with appropriate CIDR range.

    In each AZ, create:

        1 Public Subnet (for web servers, ~500 hosts)

        1 Private Subnet (for application servers, ~1000 hosts)

    Create and associate route tables:

        Public Subnets → Public Route Table (with IGW)

        Private Subnets → Private Route Table (no internet access)

    Create AWS Flow Logs and send the logs to s3.

--- 
To  setup AWS CLI first of all we need to download aws cli tool and configure it with our credentials. 
![alt text](materials/image.png)

Then create access key and secret key from AWS IAM console. and download the csv file

![alt text](materials/image-1.png)
![alt text](materials/image-2.png)
Choose AWS CLI option.
![alt text](materials/image-3.png)
![alt text](materials/image-4.png)

![alt text](materials/image-5.png)

Next we need to configure aws cli with our credentials. To do that we can run the following command in terminal.
```bash
aws configure
```
we need to provide our access key, secret key, region and output format.
![alt text](./materials/awsconfigure.png)





![alt text](materials/image-6.png)
After configuring let's proceed to create a VPC with the following command:

```bash
aws ec2 create-vpc \
    --cidr-block 10.0.0.0/19 \
    --tag-specifications 'ResourceType=vpc,Tags=[{Key=Name,Value=group-b},{Key=Creator,Value=Asutosh-Krishna-Kushal-Madhu}]'
```
![alt text](materials/image-7.png)
After succesful connection you will be promped with the following output:

```json
{
    "Vpc": {
        "OwnerId": "702865854817",
        "InstanceTenancy": "default",
        "Ipv6CidrBlockAssociationSet": [],
        "CidrBlockAssociationSet": [
            {
                "AssociationId": "vpc-cidr-assoc-0eeed50126cfecc7c",
                "CidrBlock": "",
                "CidrBlockState": {
                    "State": "associated"
                }
            }
        ],
        "IsDefault": false,
        "Tags": [
            {
                "Key": "Name",
                "Value": "group-b"
            },
            {
                "Key": "Creator",
                "Value": "Asutosh-Krishna-Kushal-Madhu"
            }
        ],
        "VpcId": "vpc-0b264089866467daa",
        "State": "pending",
        "CidrBlock": "10.0.0.0/19",
        "DhcpOptionsId": "dopt-0bc88e2dd489b2ac5"
    }
}
```
- **Creating Subnet** we have to create private and public subnets for 3 availibility zones. 
and we have calculated the CIDR block for each subnet as follows:
![alt text](materials/image-8.png)

- To create subnet use the following command:
```bash
aws ec2 create-subnet \
    --vpc-id vpc-0b264089866467daa \
    --cidr-block 10.0.4.0/22 \
    --availability-zone us-east-1a \
    --tag-specifications 'ResourceType=subnet,Tags=[{Key=Name,Value=group-b-private-subnet-a},{Key=Creator,Value=Asutosh-Krishna-Kushal-Madhu}]'
```    
Follow same command with specific subnet name and CIDR block for each subnet.

![alt text](materials/image-9.png)
![alt text](materials/image-10.png)

After succesful creation of subnets you will be promped with following output

![alt text](materials/image-11.png)
![alt text](materials/image-12.png)
![alt text](materials/image-13.png)
```json
{
    "Subnet": {
        "AvailabilityZoneId": "use1-az6",
        "MapCustomerOwnedIpOnLaunch": false,
        "OwnerId": "702865854817",
        "AssignIpv6AddressOnCreation": false,
        "Ipv6CidrBlockAssociationSet": [],
        "Tags": [
            {
                "Key": "Creator",
                "Value": "Asutosh-Krishna-Kushal-Madhu"
            },
            {
                "Key": "Name",
                "Value": "group-b-private-subnet-a"
            }
        ],
        "SubnetArn": "arn:aws:ec2:us-east-1:702865854817:subnet/subnet-032768b23fa6a4424",
        "EnableDns64": false,
        "Ipv6Native": false,
        "PrivateDnsNameOptionsOnLaunch": {
            "HostnameType": "ip-name",
            "EnableResourceNameDnsARecord": false,
            "EnableResourceNameDnsAAAARecord": false
        },
        "SubnetId": "subnet-032768b23fa6a4424",
        "State": "available",
        "VpcId": "vpc-0b264089866467daa",
        "CidrBlock": "10.0.4.0/22",
        "AvailableIpAddressCount": 1019,
        "AvailabilityZone": "us-east-1a",
        "DefaultForAz": false,
        "MapPublicIpOnLaunch": false
    }
}
```

![alt text](materials/image-14.png)
![alt text](materials/image-15.png)
you can see the created subnets by using describe command 

![alt text](materials/image-16.png)


Next we need to create a route table for public subnets and associate it with the public subnets.
```bash
aws ec2 create-route-table \
    --vpc-id vpc-0b264089866467daa \
    --tag-specifications 'ResourceType=route-table,Tags=[{Key=Name,Value=group-b-public-rt},{Key=Creator,Value=Asutosh-Krishna-Kushal-Madhu}]'
```
we also need to create a route table for private subnets and associate it with the private subnets.
```bash
aws ec2 create-route-table \
    --vpc-id vpc-0b264089866467daa \
    --tag-specifications 'ResourceType=route-table,Tags=[{Key=Name,Value=group-b-private-rt},{Key=Creator,Value=Asutosh-Krishna-Kushal-Madhu}]'
```    
![alt text](materials/image-17.png)

![alt text](materials/image-18.png)

After succesful creation of route tables you will be promped with the following output:
```json
{
    "RouteTable": {
        "Associations": [],
        "PropagatingVgws": [],
        "RouteTableId": "rtb-03b52e6a97a718f20",
        "Routes": [
            {
                "DestinationCidrBlock": "10.0.0.0/19",
                "GatewayId": "local",
                "Origin": "CreateRouteTable",
                "State": "active"
            }
        ],
        "Tags": [
            {
                "Key": "Name",
                "Value": "group-b-public-rt"
            },
            {
                "Key": "Creator",
                "Value": "Asutosh-Krishna-Kushal-Madhu"
            }
        ],
        "VpcId": "vpc-0b264089866467daa",
        "OwnerId": "702865854817"
    },
    "ClientToken": "74ef73bc-3fa6-41ea-ac9a-c76ec5bea3c2"
}
```
Next we need to create IGW(internet gateway) and attach it to the VPC. IGW is used to allow internet access to the public subnets.
```bash
aws ec2 create-internet-gateway \
    --tag-specifications 'ResourceType=internet-gateway,Tags=[{Key=Name,Value=group-b-internet-gateway},{Key=Creator,Value=Asutosh-Krishna-Kushal-Madhu}]'    
```
You will be promped with the following output:
```json
{
    "InternetGateway": {
        "Attachments": [],
        "InternetGatewayId": "igw-0bdc8fd27def3ee65",
        "OwnerId": "702865854817",
        "Tags": [
            {
                "Key": "Name",
                "Value": "group-b-internet-gateway"
            },
            {
                "Key": "Creator",
                "Value": "Asutosh-Krishna-Kushal-Madhu"
            }
        ]
    }
}
```
After creating IGW we need to attach it to the VPC using the following command:

```bash
    
    aws ec2 attach-internet-gateway \
        --internet-gateway-id igw-0bdc8fd27def3ee65 \
        --vpc-id vpc-0b264089866467daa    
```    
![alt text](materials/image-19.png)

Now we need to create a route in the public route table to allow internet access to the public subnets. and used the igw that we have just created 

```bash
    aws ec2 create-route \
    --route-table-id rtb-03b52e6a97a718f20 \
    --destination-cidr-block 0.0.0/0 \
    --gateway-id igw-0bdc8fd27def3ee65
```

Next we need to associate the public route table with the public subnets. We can do this by using the following command:

```bash
aws ec2 associate-route-table \
    --subnet-id subnet-0b1c2d3e4f5g6789 \
    --route-table-id rtb-03b52e6a97a718f20
```
Repeat this command for each public subnet that you have created.


![alt text](materials/image-20.png)
You need to associate private route table with private subnets using the following command:



![alt text](materials/image-21.png)
```bash
aws ec2 associate-route-table \
    --subnet-id subnet-0b1c2d3e4f5g6789 \
    --route-table-id rtb-0a1b2c3d4    
```
Repeat this command for each private subnet that you have created.
![alt text](materials/image-22.png)
You can see the visual representation of the VPC and subnets in the AWS console.
where we can clearly see that 3 public subnets are associated with public route table and 3 private subnets are associated with private route table.
and the public route table has a route to the internet gateway.

![alt text](materials/image-23.png)
TO store the flow logs we need to create a s3 bucket and then create a flow log and send the logs to the s3 bucket.
```bash
aws s3api create-bucket --bucket group-b-flow-logs --region us-east-1 --create-bucket-configuration LocationConstraint=us-east-1 \
{
"location": "/group-b-flow-logs"
}

```
Now Tag your bucket with appropriate tags
```bash
aws s3api put-bucket-tagging --bucket group-b-flow-logs --tagging 'TagSet=[{Key=Name,Value=group-b-flow-logs},{Key=Creator,Value=Asutosh-Krishna-Kushal-Madhu}]'
```


![alt text](materials/image-24.png)

![alt text](materials/image-25.png)
Create Flow log for the VPC and send the logs to the s3 bucket that we have just created.


![alt text](materials/image-26.png)
```bash
aws ec2 create-flow-logs \
    --resource-type VPC \
    --resource-id vpc-0b264089866467daa \
    --traffic-type ALL \
    --log-destination-type s3 \
    --log-destination arn:aws:s3:::group-b-flow-logs \
    --tag-specifications 'ResourceType=flow-log,Tags=[{Key=Name,Value=group-b-flow-log},{Key=Creator,Value=Asutosh-Krishna-Kushal-Madhu}]'
```


![alt text](materials/image-27.png)
Now lets create a EC2 instance in the public subnet to test the internet access. 
```bash
aws ec2 run-instances \
    --image-id ami-0c55b159cbfafe1f0 \
    --count 1 \
    --instance-type t2.micro \    
    -- network-interfaces '[
        {
            "SubnetId": "subnet-0b1c2d3e4f5g6789",
            "DeviceIndex": 0,
            "AssociatePublicIpAddress": true
        }
    ]' \
    --tag-specifications 'ResourceType=instance,Tags=[{Key=Name,Value=group-b-public-instance},{Key=Creator,Value=Asutosh-Krishna-Kushal-Madhu}]'
 
```
![alt text](materials/image-28.png)

Sent VPC peering request to Group C.

To send VPC peering to another vpc we have tied our project with group c 
```bash
aws ec2 create-vpc-peering-connection \
    --vpc-id vpc-0b264089866467daa \
    --peer-vpc-id <id> \
```    

![alt text](materials/image-29.png)

Request accepted by Group C
After group C accepted our peer request. we can see accepted request in the CLI.
![alt text](materials/image-31.png)

![alt text](materials/image-30.png)
Now create a route in the private route table to allow access to the VPC that we have just peered with.

- Creating private instance first

![alt text](materials/image-32.png)
- creating Route Table 


![alt text](materials/image-33.png)
- Ping to another machine in the peered VPC

![alt text](materials/image-34.png)

![alt text](materials/image-35.png)

##  Research on how resources in the private subnet can access the internet for software updates or package downloads without using NAT Gateway.

Resources in a private subnet can access the internet for software updates or package downloads without using a NAT Gateway by using a **VPC Endpoint**. A VPC Endpoint allows private connections between your VPC and supported AWS services without requiring an internet gateway, NAT device, VPN connection, or AWS Direct Connect connection.


There are two main types:

- **Interface endpoint** – works like a private ENI (Elastic Network Interface) in your VPC that connects to services like SSM or Secrets Manager.

-  **Gateway endpoint** – mainly for S3 and DynamoDB; you route traffic to it using a route table.

The main benefit: more secure and cheaper, since you avoid NAT costs and internet exposure.
 # less money more HONEY

## 7.  Create a Record with appropriate record type into [devsecops.prajeshpradhan.com.np](http://devsecops.prajeshpradhan.co.np) hosted zone with subdomain <name>.[devsecops.prajeshpradhan.com.np](http://devsecops.prajeshpradhan.com.np) and point it to an Amazon linux instance with nginx installed on https.

To create a record in the hosted zone `devsecops.prajeshpradhan.com.np` and point it to an Amazon Linux instance with Nginx installed, follow these steps:

## create a machine 
![alt text](./materials/ec2create.png)
![](./materials/us-east-1.console.aws.amazon.com_ec2_home_region=us-east-1.png)
add port 80 and 22 in security group

1. **Create an A Record**:
   - Go to the Route 53 console.
   - Select the hosted zone `devsecops.prajeshpradhan.com.np`.
   - Click on "Create Record".
   - Choose "A – IPv4 address" as the record type.
   - Enter the subdomain name (e.g., `myapp.devsecops.prajeshpradhan.com.np`).
   - In the value field, enter the public IP address of your Amazon Linux instance where Nginx is installed.
   - Set the TTL (Time to Live) as per your requirement (e.g., 300 seconds).
   - Click "Create records".
   ![alt text](./materials/route53.png)

2. **Install Nginx on the Amazon Linux Instance**:
   - SSH into your Amazon Linux instance.
   - install Nginx using the following commands:
```bash
     sudo yum update -y
     sudo amazon-linux-extras install nginx1 -y
     sudo systemctl start nginx
     sudo systemctl enable nginx
```

![alt text](./materials/nginx.png)
enable security group to allow http traffic
![alt text](./materials/sg.png)

setting up nginx with certbot 
```bash
sudo yum install -y certbot python3-certbot-nginx
sudo certbot --nginx -d kushal.devsecops.prajeshpradhan
.com.np
```
Follow the instructions to obtain and install the SSL certificate. Certbot will automatically configure Nginx to use the certificate.

![alt text](./materials/nginx-setup.png)
![alt text](./materials/conf-edit.png)

![alt text](./materials/hosted.png)
[kushal](http://kushal.devsecops.prajeshpradhan.com.np/)

## enabling https
![alt text](./materials/https.png)