## Architecture Diagram
```mermaid 
graph TD
    subgraph "Host OS"
        Browser["Browser<br/>(Chrome, Firefox, etc.)"]
    end

    Browser -->|HTTP/HTTPS| NGINX

    subgraph "Virtual Machine (VM)"
        NGINX["Nginx Reverse Proxy<br/>(SSL + Load Balancer)"]
        Frontend["Frontend App<br/>/ (Static Build)"]

        subgraph "Backend A"
            A1["Backend A1 (PORT 3000)"]
            A2["Backend A2 (PORT 3010)"]
        end

        subgraph "Backend B"
            B1["Backend B1 (PORT 3001)"]
            B2["Backend B2 (PORT 3002)"]
        end
    end

    NGINX --> Frontend
    NGINX -->|/api & /admin| A1
    NGINX -->|/api & /admin| A2
    NGINX -->|/api & /admin| B1
    NGINX -->|/api & /admin| B2

```
## Running 2 instances of each backend server 
 **using nohup :** 
`PORT=3000 nohup yarn start & > /dev/null 2>&1` <br/>
`PORT=3010 nohup yarn start & > /dev/null 2>&1` <br/>
`PORT=3001 nohup yarn start & > /dev/null 2>&1`  
`PORT=3002 nohup yarn start & > /dev/null 2>&1`

 port 3000 and 3010 for Backend A, and port 3001 and 3002 for Backend B.

## Running the frontend application using Nginx 
**Install Nginx in fedora**    
`sudo dnf install nginx -y`

**Start Nginx**
`sudo systemctl start nginx`

**Enable Nginx to start on boot**
`sudo systemctl enable nginx`

**Copy the static build of the frontend app to Nginx's default directory**
`cp frontend/dist/* /var/www/html/`

## Create Nginx configuration files
create a nginx conf file in `/etc/nginx/sites-available/` and link them to `/etc/nginx/sites-enabled/`
using `ln -s /etc/nginx/sites-available/*.conf /etc/nginx/sites-enabled/`

## Nginx configuration file for FE 
```nginx
server {
    listen 80;        # It will listen on port 80
    server_name localhost; # Name of the server
    root /var/www/html;    # Root directory of html files
    index index.html;
    location / {
        try_files $uri $uri/ /index.html;
    }
}
```    
## Change the default Nginx configuration file
- remove the default `::80` server block in `/etc/nginx/nginx.conf`
- add the following lines to the `http` block in `/etc/nginx/nginx.conf`
```nginx
include /etc/nginx/sites-enabled/*.conf;
```
## Check the availibility of hosted application in Host's Browser 
Open the browser and navigate to `http://<vm-ip>:80` to access the frontend application.

if the application is not accessible it might be due to SELinux or firewall settings. You can disable SELinux temporarily using the command:
```bash
sudo setenforce 0
```
or you can allow Nginx through the firewall using:
```bash
sudo firewall-cmd --permanent --add-service=http
sudo firewall-cmd --reload
```
## Make /var/www/html/ directory as webcontent [SELinux context]
```bash
sudo chown -R nginx:nginx /var/www/html/
```
```bash
semanage fcontext -a -t httpd_sys_content_t "/var/www/html(/.*)?"
``` 
```bash 
restorecon -Rv /var/www/html/
```
This will ensure that the Nginx server can read the files in the `/var/www/html/` directory. and the SELinux context is set correctly for the web content. 

## Create Nginx Configuration File for backend A and B  
first of all check if the backends are running in correct ports using the command:
```bash
 sudo lsof -i -P -n | grep LISTEN | grep -E ':(3000|3001|3002|3010|443|80)' 
``` 
it should return something like this:
![alt text](./materials/ports.png)

## Create SSL certificates using OpenSSL 
1. **Generate a private key:**
```bash
 openssl genrsa -out /etc/ssl/myapplication.com/KUSHAL-ORG.key 4096
``` 
2. **Create a Certificate Signing Request (CSR):**
```bash
 openssl genrsa -out /etc/ssl/myapplication.com/KUSHAL-ORG.key 4096
 openssl req -new -key /etc/ssl/myapplication.com/KUSHAL-ORG.key -out /etc/ssl/myapplication.com/KUSHAL-ORG.csr
```
3. **Generate a key pair and self-signed certificate:**

```bash
 openssl genrsa -out /etc/ssl/myapplication.com/myapplication.com.key 4096 
```
4. **Create csr (Certificate Signing Request) file:**
```bash
 openssl req -new -key /etc/ssl/myapplication.com/myapplication.com.key -out /etc/ssl/myapplication.com/myapplication.com.csr
```
5. **Sign the CSR with the CA certificate to create the final certificate:**
```bash 
 openssl x509 -req -in /etc/ssl/myapplication.com/myapplication.com.csr -CA /etc/ssl/myapplication.com/KUSHAL-ORG.crt -CAkey /etc/ssl/myapplication.com/KUSHAL-ORG.key -CAcreateserial -out /etc/ssl/myapplication.com/myapplication.com.crt -days 365 -sha256
``` 
6. **Combine the certificate and key into a single file:**
```bash
 cat /etc/ssl/myapplication.com/myapplication.com.crt /etc/ssl/myapplication.com/myapplication.com.key > /etc/ssl/myapplication.com/fullchain.crt
```


## Nginx configuration file for Backend A and B
```nginx
 upstream api_backend1 {
       server 127.0.0.1:3000 weight=2 max_fails=3 fail_timeout=10s;
       server 127.0.0.1:3010 weight=1 max_fails=3 fail_timeout=10s;
}


upstream api_backend2 {

        server 127.0.0.1:3001 weight=2 max_fails=3 fail_timeout=10s;
        server 127.0.0.1:3002 weight=1 max_fails=3 fail_timeout=10s;

}
``` 
Those upstream blocks define the backend servers for the API requests. The `weight` parameter determines how much traffic each server will receive, and `max_fails` and `fail_timeout` are used for health checks. 

```nginx
server {


  listen 443 ssl;
  server_name myapplicatio.com www.myapplication.com;

#### Use the Certificates generated above
  ssl_certificate /etc/ssl/myapplication.com/fullchain.crt;
  ssl_certificate_key /etc/ssl/myapplication.com/myapplication.com.key;

  root /var/www/html/;
  index index.html;

  location / {
    try_files $uri $uri/ /index.html;
  }

  location /api/users/ {
  proxy_pass https://api_backend1;

    proxy_set_header Host $host;
    proxy_set_header X-Real-IP $remote_addr;
    proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    proxy_set_header X-Forwarded-Proto $scheme;


          
  }

  location /api/blogs/ {
    proxy_pass https://api_backend2;
    proxy_set_header Host $host;
    proxy_set_header X-Real-IP $remote_addr;
    proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    proxy_set_header X-Forwarded-Proto $scheme;
  }

  location /api/comments/ {
    proxy_pass https://api_backend2;
    proxy_set_header Host $host;
    proxy_set_header X-Real-IP $remote_addr;
    proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    proxy_set_header X-Forwarded-Proto $scheme;
  }
}
```
add the above configuration in a file named `myapplication.com.conf` in `/etc/nginx/sites-available/` and link it to `/etc/nginx/sites-enabled/` using the command:
```bash
sudo ln -s /etc/nginx/sites-available/myapplication.com.conf /etc/nginx/sites-enabled/
```
## Restart Nginx to apply the changes
```bash
sudo systemctl restart nginx
```
## Check the Nginx configuration for errors
```bash
sudo nginx -t
```
If there are no errors, you should see a message indicating that the configuration is successful.

## create a hosts file entry
To access the application using a custom domain, you can add an entry to your `/etc/hosts` file on the host machine. Open the file with a text editor and add the following line
```bash
<vm-ip> myapplication.com www.myapplication.com
```
Replace `<vm-ip>` with the actual IP address of your VM.

## Add the host file entry in Host OS
To access the application using a custom domain, you can add an entry to your `/etc/
hosts` file on the host machine. Open the file with a text editor and add the following line **in my case (arch linux)**
```bash
<vm-ip> myapplication.com www.myapplication.com
```
Replace `<vm-ip>` with the actual IP address of your VM.
## Access the application
Open your browser and navigate to `https://myapplication.com` or `https://www.myapplication.com`. You should see the frontend application served by Nginx, and the API requests will be proxied to the appropriate backend servers based on the defined routes.

![alt text](./materials/application.png)

## check the certificate details 
You can check the certificate details in your browser by clicking on the padlock icon in the address bar and viewing the certificate information. You should see the details of the self-signed certificate you created earlier.
![alt text](./materials/certificate.png)

![alt text](./materials/backendpool.png)

## Health checks 
Add a route in each backend application and return a simple message like "Backend A is running" or "Backend B is running". This will help you verify that the backend applications are up and running.
![alt text](./materials/health-check.png)
