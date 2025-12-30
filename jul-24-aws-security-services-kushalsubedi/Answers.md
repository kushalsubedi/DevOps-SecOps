
## Aws Security Lab
Aws security lab is a aws provided service that helps you to learn about security in aws. It provides a set of labs that you can use to learn about different security topics in aws. The labs are designed to be hands-on and interactive, so you can learn by doing.

![alt text](/materials/image.png)
Their are different labs available in the aws security lab, such as:
**operational Excellence**, **security**, **reliability**, **performance efficiency**, and **cost optimization**. Each lab has a set of tasks that you can complete to learn about the topic.
## How to use Aws Security Lab
1. Go to the [Aws Security Lab](https://securitylab.aws/) website.
2. Sign in with your AWS account.
3. Select a lab from the list of available labs.
4. Follow the instructions in the lab to complete the tasks.

## GuardDuty
GuardDuty is a threat detection service that continuously monitors for malicious activity and unauthorized behavior to protect your 
**Using Guardduty**:
you can list detectors by using the following command:
```bash
aws guardduty list-detectors
```
To generate sample findings, you can use the following command:
```bash
aws guardduty list-findings --detector-id <detector-id>
```
using the command you can list the findings:
that will give you a list of findingids, you can use the following command to get the details of a specific finding:
```bash
aws guardduty get-findings --detector-id <detector-id> --finding-id <finding-id>
```
![alt text](/materials/image-1.png)

I have choose a rendom findingid to explain the details of the finding:
```bash
aws guardduty get-findings --detector-id a8cc1d55767e17ab87a7aef3c5f06936 --finding-id 22cc1dde97a708ac091f5926833f7582
```

![alt text](/materials/image-2.png)
1. **Finding ID:** `22cc1dde97a708ac091f5926833f7582`
2. **Detector ID:** `a8cc1d55767e17ab87a7aef3c5f06936`
3. **Severity:** **8.0** (High severity — immediate attention needed).
4. **Finding Type:** `Policy:S3/BucketAnonymousAccessGranted` — This indicates an S3 bucket was made publicly accessible to **anonymous (unauthenticated) users**.
5. **Finding Created At:** `2025-07-24T09:21:50.926Z`.
 
6. **Affected Bucket:** `samikshapaudel.devsecops.prajeshpradhan.com.np` (in **us-east-1** region).
7. **Action Performed:** `PutBucketPolicy` — The bucket policy was modified to grant **public read access**.
8. **Who Made the Change:** IAM User `samikshapaudel` using **Access Key ID** `AKIA2HJQR2FQ2FZUCG3V`.
9. **Source Location:** Kathmandu, Nepal (`182.93.83.51`), ISP: Subisu Cablenet Pvt Ltd.
10. **Caller Type:** Remote IP (outside AWS infrastructure).

11. **Public Read Access:** **Allowed** via bucket policy (Anyone on the internet can read objects).
12. **Public Write Access:** Not allowed.
13. **S3 Block Public Access Settings:** **Disabled** — meaning AWS account and bucket-level "Block Public Access" protections were turned off (`BlockPublicPolicy: false`, `BlockPublicAcls: false`).

## Second report 
![alt text](/materials/image-3.png)
- **Finding ID:** f6514b58f1014b0583e061d806307088  
- **Title:** A resource of type EKSCluster has attempted a defense evasion technique using Ptrace.  
- **Description:** Process `GeneratedFindingProcessName` in `GeneratedFindingEKSClusterName` has attempted an anti-debugging technique using `Ptrace`.  
- **Type:** DefenseEvasion:Runtime/PtraceAntiDebugging  
- **Severity:** 2.0 (Low)  
- **Status:** Archived  
- **Created At:** 2025-07-24T04:28:58.809Z  
- **Last Updated:** 2025-07-27T12:47:31.552Z 

- **"VpcId**: vpc-generatedvpcid1
**Network Interfaces & IPs:**

| Network Interface ID | Private IP | Public IP     | Subnet ID                | VPC ID                  |
|----------------------|-----------|--------------|--------------------------|-------------------------|
| eni-abcdef00         | 10.0.0.1  | 198.51.100.1 | GeneratedFindingSubnetId1 | vpc-generatedvpcid1     |
| eni-abcdef01         | 10.0.0.2  | 198.51.100.2 | GeneratedFindingSubnetId2 | vpc-generatedvpcid2     |
| eni-abcdef02         | 10.0.0.3  | 198.51.100.3 | GeneratedFindingSubnetId3 | vpc-generatedvpcid3     |
| eni-abcdef03         | 10.0.0.4  | 198.51.100.4 | GeneratedFindingSubnetId4 | vpc-generatedvpcid4     |

**Security Groups:**
- GeneratedFindingSecurityGroupName1 (GeneratedFindingSecurityId1)  
- GeneratedFindingSecurityGroupName2 (GeneratedFindingSecurityId2)  
- GeneratedFindingSecurityGroupName3 (GeneratedFindingSecurityId3)  
- GeneratedFindingSecurityGroupName4 (GeneratedFindingSecurityId4)  
- 

## Inspector 
aws inspector is a service that help us to find vulnerabilities in our aws resources. It provides a set of rules that we can use to scan your resources for vulnerabilities. The rules are based on the Common Vulnerabilities and Exposures (CVE) database, which is a publicly available database of known vulnerabilities.


![alt text](/materials/image-4.png)
![alt text](/materials/image-5.png)
![alt text](/materials/image-6.png)

## WAF 
waf is a web application firewall that helps us to protect our web applications from common web exploits that could affect application availability, compromise security, or consume excessive resources. It provides a set of rules that we can use to filter web traffic and block malicious requests.

**Create EC2 instance**:
host your application on an EC2 instance. You can use the following command to create an EC2 instance:

![alt text](/materials/image-7.png)
After that create an ALB and attach the EC2 instance to the ALB. You can use the following command to create an ALB:

**Creating WAF**:
GO to the WAF console and create a new WAF for ALB. 

choose the 'aws managed rule groups' and select the 'AWS-AWSManagedRulesCommonRuleSet' rule group. This rule group provides protection against common web exploits such as SQL injection and cross-site scripting (XSS).

![alt text](/materials/image-8.png)
![alt text](/materials/image-12.png)

![alt text](/materials/image-9.png)
![alt text](/materials/image-10.png)

## Application after Enabiling WAF
i tried to perform sqli attack on the server, before using WAF it was successful, but after enabling WAF it was blocked.
![alt text](/materials/image-11.png)

