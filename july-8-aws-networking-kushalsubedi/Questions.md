1.  Why is subnetting necessary in large VPCs? Explain using a scenario where you have applications with public APIs, internal databases, and backend services.

2.  Compare Public Subnets, Private Subnets. At least 4 points each. Include real-world AWS services (e.g., EC2, RDS) that fit each.

3.  Multiple VPC & On-Premises Connectivity. Out of these components (AWS Direct Connect, AWS Transit Gateway, AWS Site-to-Site VPN, AWS Client VPN), pick one for:

    -   Connecting 10+ VPCs

    -   Connecting on-premises to AWS

4.  Build a VPC with CLI
    Create a S3 Endpoint and appropriate route for it.

    Create a VPC with appropriate CIDR range.

    In each AZ, create:

        1 Public Subnet (for web servers, ~500 hosts)

        1 Private Subnet (for application servers, ~1000 hosts)

    Create and associate route tables:

        Public Subnets → Public Route Table (with IGW)

        Private Subnets → Private Route Table (no internet access)

    Create AWS Flow Logs and send the logs to s3.

5.  Peer the VPC with another Fellow.

6.  Research on how resources in the private subnet can access the internet for software updates or package downloads without using NAT Gateway.

7.  Create a Record with appropriate record type into [devsecops.prajeshpradhan.com.np](http://devsecops.prajeshpradhan.co.np) hosted zone with subdomain <name>.[devsecops.prajeshpradhan.com.np](http://devsecops.prajeshpradhan.com.np) and point it to an Amazon linux instance with nginx installed on https.