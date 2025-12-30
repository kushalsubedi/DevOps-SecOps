1. Create a lambda function to print the sum of numbers passed in the event.<br/>
AC-1: When I pass the following json object in event<br/>
{“numbers” : [1,2,3]}, the lambda function should return 6.


2. Make the lambda function to compress JPEG images which executes automatically when an object is uploaded to the S3 bucket.<br/>
AC-1: It should only compress JPEG (.jpeg) files. Otherfiles, should stay as they are.<br/>
AC-2: The images uploaded to /uncompressed/ folder should be compressed and stored into the /compressed/ folder.<br/>


3. Create lambda functions which returns 200 OK response as {“msg”: “Hello fellow!”} and Expose the lambda function URL.

4. Create two lambda functions which returns 200 OK response as {“msg”: “Hello guest!”} and another lambda function should return 200 OK response with {“msg” : “Hello {dynamicRouteName}!” and expose it with API Gateway.<br/>
AC-1: When I hit GET / request in the API Gateway, it should return {“msg”: “Hello guest!”}.<br/>
AC-2: When I hit GET /intern request in the API gateway, it should return {“msg” : “Hello intern!”}<br/>
AC-2: The path /intern can be anything and the message should reflect it.<br/>

5. Deploy the previously developed class-based application to AWS Lambda by using ecr(optional) and CICD.Integrate it with Amazon API Gateway to expose a public HTTP endpoint that is accessible only from the office IP address and connect to a private PostgreSQL RDS instance Then, map a custom domain using Amazon Route 53 to provide user-friendly access.<br/>

Note: Use Terraform to provision all the resources described above and also submit architecture diagram for question 5
