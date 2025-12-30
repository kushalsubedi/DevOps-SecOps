## Before jumping into application deplyment.
I'm using kubeadm cluster that i have created in my previous class. and i have used the kubeadm config in my local machine. so that i donot have to ssh into the master node everytime., To do so follow given steps:
1. Install kubectl in your local machine.
2. copy the kubeadm config file from master node to your local machine.
```bash 
cat /etc/kubernetes/admin.conf
```
now copy that output and paste it under `~/.kube/config` in your local machine.

```bash
mv ~/.kube/config ~/.kube/config.baka
echo "paste the kubeadm config file here" > ~/.kube/config
```

Now i can use kubeadm cluster from my local machine without sshing into the master node.

We can see that it is working fine 
![alt text](materials/image-2.png)

## ETCD database and its role in k8s cluster
ETCD is a distributed key-value store that is used to store the configuration data of a k8s cluster. It is the backbone of the k8s cluster and stores all the data related to the cluster state, including the state of the nodes, pods, services, and other resources.



## k8s ingress controller

### What is a k8s Ingress Controller?

A k8s Ingress controller is a special load balancer that manages external access to services in a k8s cluster. It acts as an entry point for external traffic and routes requests to the appropriate services based on defined rules.

```mermaid
graph TD;
    A[external traffic] -->|Ingress rules| B(ingress controller)
    B --> C[Service A]
    B --> D[Service B]
    B --> E[Service C]
```

### Key Components:

1. **Ingress Resource**: A k8s API object that defines rules for routing external HTTP/HTTPS traffic to services
2. **Ingress Controller**: The actual implementation that reads Ingress resources and configures the underlying load balancer

### Popular Ingress Controllers:

- **NGINX Ingress Controller**
- **Traefik**
- **HAProxy**
- **AWS ALB Controller**
- **GCE Ingress**

### Benefits of Ingress Controllers:

- **Centralized routing**: Single entry point for multiple services
- **SSL termination**: Handle HTTPS certificates at the ingress level
- **Path-based routing**: Route traffic based on URL paths
- **Host-based routing**: Route traffic based on domain names
- **Load balancing**: Distribute traffic across multiple pods

### Nginx Ingress Controller Deployment

To deploy the Nginx Ingress controller, you can use the official manifests:

```bash

kubectl apply -f https://raw.githubusercontent.com/k8s/ingress-nginx/controller-v1.8.2/deploy/static/provider/cloud/deploy.yaml
```

**using helm**:

```bash
# Add the ingress-nginx repository
helm repo add ingress-nginx https://kubernetes.github.io/ingress-nginx

helm repo update

# Install the ingress controller
helm install ingress-nginx ingress-nginx/ingress-nginx \
  --namespace ingress-nginx --create-namespace \
  --set controller.service.type=LoadBalancer \
  --set controller.publishService.enabled=true
```


![alt text](materials/image.png)

**Checking ingress controller status**:

```bash
kubectl get pods -n ingress-nginx
```
![alt text](materials/image-1.png)

### Adding Metallb for Load Balancing
Metallb is a load-balancer implementation for bare-metal Kubernetes clusters. It allows you to expose services externally by assigning them an IP address from a pool of addresses. 

TO instyall metallb use following command:

```bash
helm repo add metallb https://metallb.github.io/metallb
helm repo update

helm install metallb metallb/metallb \
  --create-namespace \
  --namespace metallb-system
```
Next we need to add Ip address pool for metallb to use. Create a Ip pool 
```yaml
apiVersion: metallb.io/v1beta1
kind: IPAddressPool
metadata:
  name: my-ip-pool
  namespace: metallb-system
spec:
  addresses:
  - 192.168.121.200-192.168.121.210
---
apiVersion: metallb.io/v1beta1
kind: L2Advertisement
metadata:
  name: l2-advertisement
  namespace: metallb-system
spec:
  ipAddressPools:
  - my-ip-pool
```
In the above section we have created a IP address pool from 
our network range of VM.
In the below section we have created a L2 advertisement for the IP address pool we created above. 

**What is L2 Advertisement?**
L2 Advertisement is a way to advertise the IP address pool to the network. It allows the IP address pool to be used by the services in the cluster.

after applying the above manifest we can see that an External IP address is assigned to the ingress controller service.

```bash
kubectl get svc -n ingress-nginx
```
![alt text](materials/image-3.png)

## Checking the ingress controller and LB 
I have created 2 simple nginx deployment and exposed them using a service of type LoadBalancer. 
```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: nginx-home
spec:
  replicas: 1
  selector:
    matchLabels:
      app: nginx-home
  template:
    metadata:
      labels:
        app: nginx-home
    spec:
      containers:
      - name: nginx
        materials/image: nginx:alpine
        ports:
        - containerPort: 80
        volumeMounts:
        - name: home-content
          mountPath: /usr/share/nginx/html
      volumes:
      - name: home-content
        configMap:
          name: home-index
---
apiVersion: v1
kind: Service
metadata:
  name: nginx-home
spec:
  selector:
    app: nginx-home
  ports:
  - protocol: TCP
    port: 80
    targetPort: 80
---
apiVersion: v1
kind: ConfigMap
metadata:
  name: home-index
data:
  index.html: |
    <html>
    <head><title>Home</title></head>
    <body><h1>Welcome to the Home page!</h1></body>
    </html>
```
Similarly i have created another deployment for `about` page. 

Now let's add Ingress resource to route the traffic to the above services.
```yaml 
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: multi-path-ingress
  annotations:
    nginx.ingress.kubernetes.io/rewrite-target: /
spec:
  ingressClassName: nginx
  rules:
  - host: mytest.local
    http:
      paths:
      - path: /home
        pathType: Prefix
        backend:
          service:
            name: nginx-home
            port:
              number: 80
      - path: /about
        pathType: Prefix
        backend:
          service:
            name: nginx-about
            port:
              number: 80

```
Now we cann apply our manifest and check the ingress resource. 

![alt text](materials/image-4.png)

Now you can test by using curl command
```bash
curl -H "Host: mytest.local" http://localhost:8080/home
```

![alt text](materials/image-5.png)

Let's add the externalip to our `/etc/hosts` file to access the service using the hostname `mytest.local`.

```bash
echo "192.168.121.200 mytest.local" | sudo tee -a /etc/hosts
```
![alt text](materials/image-6.png)

Now we can directly curl the service using the hostname.
```bash
curl http://mytest.local/home
```
![alt text](materials/image-7.png)

**In Browser:**

Open your browser and navigate to `http://mytest.local/home` and `http://mytest.local/about` to see the respective pages.

![alt text](materials/image-8.png)

![alt text](materials/image-9.png)

**Architecture Diagram:**

![alt text](materials/image-11.png)

## Three tier application with Ingress 

3 tier application consist a frontend service, backend service and a database service.
We are deploying our previously created blog application as a 3 tier application.

Create a frontend deployment and service that will be responsible for serving the blog application frontend part.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: frontend
spec:
  replicas: 1
  selector:
    matchLabels:
      app: frontend
  template:
    metadata:
      labels:
        app: frontend
    spec:
      containers:
      - name: frontend
        materials/image: kushalsubedi/frontend:v3.0.0
        ports:
        - containerPort: 80
      volumes:
      - name: frontend-env
        configMap:
          name: frontend-env
---
apiVersion: v1
kind: Service
metadata:
  name: frontend
spec:
  selector:
    app: frontend
  ports:
  - protocol: TCP
    port: 80
    targetPort: 80
```
In this above manifest we have created a deployment for frontend service and i have create fe service and expose port 80. 

I have also update my previous ingress resource to route the traffic to the frontend service.

```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: multi-path-ingress
  annotations:
    nginx.ingress.kubernetes.io/rewrite-target: /
spec:
  ingressClassName: nginx
  rules:
  - host: blog.local
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: frontend
            port:
              number: 80
```

Create a backend1 and backend2 deployment and service that will be responsible for serving the blog application backend part.

```yaml 
apiVersion: apps/v1
kind: Deployment
metadata:
  name: backend1
spec:
  replicas: 1
  selector:
    matchLabels:
      app: backend1
  template:
    metadata:
      labels:
        app: backend1
    spec:
      containers:
      - name: backend1
        materials/image: kushalsubedi/backend1:v2.0.0
        ports:
        - containerPort: 3000
      volumes:
      - name: backend1-env
        configMap:
          name: backend1-env
---
apiVersion: v1
kind: Service
metadata:
  name: backend1
spec:
  selector:
    app: backend1
  ports:
  - protocol: TCP
    port: 3000
    targetPort: 3000
```

**Backend2 Deployment and Service:**

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: backend2
spec:
  replicas: 1
  selector:
    matchLabels:
      app: backend2
  template:
    metadata:
      labels:
        app: backend2
    spec:
      containers:
      - name: backend2
        materials/image: kushalsubedi/backend2:v2.0.0
        ports:
        - containerPort: 3001
      volumes:
      - name: backend2-env
        configMap:
          name: backend2-env
---
apiVersion: v1
kind: Service
metadata:
  name: backend2
spec:
  selector:
    app: backend2
  ports:
  - protocol: TCP
    port: 3001
    targetPort: 3001
```

**Update Ingress resource for backend services:**

```yml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: multi-path-ingress
  annotations:
    nginx.ingress.kubernetes.io/rewrite-target: /
spec:
  ingressClassName: nginx
  rules:
  - host: blog.local
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: frontend
            port:
              number: 80
      - path: /api/users
        pathType: Prefix
        backend:
          service:
            name: backend1
            port:
              number: 3000
      - path: /api/blogs
        pathType: Prefix
        backend:
          service:
            name: backend2
            port:
              number: 3001
```



## Checking the frontend being served by the ingress controller
After applying the above manifests, you can check the frontend service by accessing it through the ingress controller


![alt text](materials/image-12.png)

We can see our frontend application is deployed and accessible via the ingress controller.

## Create Backend Deployments. 
We have 2 backend services, backend1 and backend2. Backend1 is responsible to create user and save user data to the database. Backend2 is responsible to create blog and save blog data to the database.

let's create backend1 and backend2 deployments and service.

**Backend1 Deployment and Service:**
```yml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: backend1
spec:
  replicas: 1
  selector:
    matchLabels:
      app: backend1
  template:
    metadata:
      labels:
        app: backend1
    spec:
      containers:
      - name: backend1
        materials/image: kushalsubedi/backend1:v4.0.0
        ports:
        - containerPort: 3000
        envFrom:
        - configMapRef:
            name: backend1-env
        env:
        - name: DB_PASSWORD
          valueFrom:
            secretKeyRef:
              name: backend1-secrets
              key: DB_PASSWORD
        - name: CLERK_SECRET_KEY
          valueFrom:
            secretKeyRef:
              name: backend1-secrets
              key: CLERK_SECRET_KEY
        - name: CLERK_PUBLISHABLE_KEY
          valueFrom:
            secretKeyRef:
              name: backend1-secrets
              key: CLERK_PUBLISHABLE_KEY
---
apiVersion: v1
kind: Service
metadata:
  name: backend1
spec:
  selector:
    app: backend1
  ports:
  - protocol: TCP
    port: 3000
    targetPort: 3000


```
**Backend2 Deployment and Service:**
```yml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: backend2
spec:
  replicas: 1
  selector:
    matchLabels:
      app: backend2
  template:
    metadata:
      labels:
        app: backend2
    spec:
      containers:
      - name: backend2
        materials/image: kushalsubedi/backend2:v4.0.0
        ports:
        - containerPort: 3001
        envFrom:
        - configMapRef:
            name: backend2-env
        env:
        - name: DB_PASSWORD
          valueFrom:
            secretKeyRef:
              name: backend2-secrets
              key: DB_PASSWORD
        - name: CLERK_SECRET_KEY
          valueFrom:
            secretKeyRef:
              name: backend2-secrets
              key: CLERK_SECRET_KEY
        - name: CLERK_PUBLISHABLE_KEY
          valueFrom:
            secretKeyRef:
              name: backend2-secrets
              key: CLERK_PUBLISHABLE_KEY
---
apiVersion: v1
kind: Service
metadata:
  name: backend2
spec:
  selector:
    app: backend2
  ports:
  - protocol: TCP
    port: 3001
    targetPort: 3001
```
The above backend1 and backend2 deployments are using the materials/images `kushalsubedi/backend1:v4.0.0` and `kushalsubedi/backend2:v4.0.0` respectively. These materials/images are built with the necessary environment variables and secrets to connect to the database and Clerk authentication service.

**Backend 1 and Backend2 Config map**
```yml

apiVersion: v1
kind: ConfigMap
metadata:
  name: backend1-env
  namespace: default
data:
  PORT: "3000"
  DB_PORT: "5432"
  DB_HOST: "postgres.default.svc.cluster.local"
  DB_CLIENT: "pg"
  NODE_ENV: "local"
  FRONTEND_URL: "https://blog.local"
---
apiVersion: v1
kind: ConfigMap
metadata:
  name: backend2-env
  namespace: default
data:
  PORT: "3001"
  DB_PORT: "5432"
  DB_HOST: "postgres.default.svc.cluster.local"
  DB_CLIENT: "pg"
  NODE_ENV: "local"
  FRONTEND_URL: "https://blog.local"
```
I have added relavent environment variables to the config maps for backend1 and backend2 deployments. While i also have added secrets for database password and Clerk authentication keys.
**Backend Secrets:**
```yml
apiVersion: v1
kind: Secret
metadata:
  name: backend1-secrets
type: Opaque
stringData:
  DB_PASSWORD: "0000"
  CLERK_SECRET_KEY: "****"
  CLERK_PUBLISHABLE_KEY: "****"
---
apiVersion: v1
kind: Secret
metadata:
  name: backend2-secrets
type: Opaque
stringData:
  DB_PASSWORD: "0000"
  CLERK_SECRET_KEY: "sk_test_tFTEZn6QogIWeBc8XBLVt4juxAIEXzz2Coyg9Dc6Mv"
  CLERK_PUBLISHABLE_KEY: "pk_test_cmVndWxhci1zYXR5ci0zMS5jbGVyay5hY2NvdW50cy5kZXYk"
---
```
I have used the secrets and config in backend1 and backend2 deployments. 

```yml
        envFrom:
        - configMapRef:
            name: backend1-env
        env:
        - name: DB_PASSWORD
          valueFrom:
            secretKeyRef:
              name: backend1-secrets
              key: DB_PASSWORD
        - name: CLERK_SECRET_KEY
          valueFrom:
            secretKeyRef:
              name: backend1-secrets
              key: CLERK_SECRET_KEY
        - name: CLERK_PUBLISHABLE_KEY
          valueFrom:
            secretKeyRef:
              name: backend1-secrets
              key: CLERK_PUBLISHABLE_KEY
```
Now we need to update our ingress resource to route the traffic to the backend services.
```yml
      - path: /api/users
        pathType: Prefix
        backend:
          service:
            name: backend1
            port:
              number: 3000
      - path: /api/blogs
        pathType: Prefix
        backend:
          service:
            name: backend2
            port:
              number: 3001
      - path: /api/comments
        pathType: Prefix
        backend:
          service:
            name: backend2
            port:
              number: 3001
```
We need to update our `ingress-resource.yaml` with above code.

let's apply the `backend1-deployment.yaml`, `backend2-deployment.yaml`, `backend-configmap.yaml`, `secret.yaml` and `ingress-resource.yaml` manifests.

```bash
kubectl apply -f backend1-deployment.yaml
kubectl apply -f backend2-deployment.yaml
kubectl apply -f backend-configmap.yaml
kubectl apply -f secret.yaml
kubectl apply -f ingress-resource.yaml
```
After applying the service check either the pods are creating, running or not also check service and ingress resource.
![alt text](materials/image-14.png)

we can see that our `backend1` and `backend2` pods service are running and ingress resource is created successfully.
now check the ingress resource by running the following command:
```bash
kubectl describe ingress multi-path-ingress
```
![alt text](materials/image-15.png)
We can see that the ingress resource is routing the traffic to the backend services correctly.

**Also check pods** 
```bash
kubectl get pods -n default

```
![alt text](materials/image-16.png)
We can see that our pods are also running, i'll explain abour postgres and database later. 

## Database Statefulset and Service
We need to create a statefulset for the postgres database 
So, **what is a StatefulSet?**
A StatefulSet is a Kubernetes resource that manages the deployment and scaling of a set of pods, providing guarantees about the ordering and uniqueness of these pods. It is used for stateful applications that require stable network identities and persistent storage. in this case postgres database is a stateful application because it requires a persistant network identity and persistent storage to store the data.

let's create a statefulset for postgres database.
```yaml
apiVersion: v1
kind: PersistentVolume
metadata:
  name: postgres-pv
spec:
  capacity:
    storage: 1Gi
  accessModes:
    - ReadWriteOnce
  persistentVolumeReclaimPolicy: Retain
  hostPath:
    path: "/data/postgres"
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: postgres-pvc
spec:
  accessModes:
    - ReadWriteOnce
  resources:
    requests:
      storage: 1Gi
  volumeName: postgres-pv
---
apiVersion: apps/v1
kind: StatefulSet
metadata:
  name: postgres
spec:
  serviceName: "postgres"
  replicas: 1
  selector:
    matchLabels:
      app: postgres
  template:
    metadata:
      labels:
        app: postgres
    spec:
      containers:
        - name: postgres
          materials/image: postgres:15-alpine
          ports:
            - containerPort: 5432
              name: postgres
          env:
            - name: POSTGRES_USER
              valueFrom:
                secretKeyRef:
                  name: database-secrets
                  key: POSTGRES_USER
            - name: POSTGRES_PASSWORD
              valueFrom:
                secretKeyRef:
                  name: database-secrets
                  key: POSTGRES_PASSWORD
            - name: POSTGRES_DB
              valueFrom:
                secretKeyRef:
                  name: database-secrets
                  key: POSTGRES_DB
          volumeMounts:
            - name: postgres-storage
              mountPath: /var/lib/postgresql/data
      volumes:
        - name: postgres-storage
          persistentVolumeClaim:
            claimName: postgres-pvc
---
apiVersion: v1
kind: Service
metadata:
  name: postgres
spec:
  type: ClusterIP
  ports:
    - port: 5432
      targetPort: 5432
  selector:
    app: postgres
```
In the above manifest we have created a PersistentVolume, PersistentVolumeClaim, StatefulSet and Service for postgres database.
The PersistentVolume is used to store the data for the postgres database, the PersistentVolumeClaim is used to claim the PersistentVolume, the StatefulSet is used to deploy the postgres database and the Service is used to expose the postgres database to the other services in the cluster. and we have also used secrets to store the database credentials.

add following code to your previous `secret.yaml` file to create secrets for the database credentials.

```yaml
apiVersion: v1
kind: Secret
metadata:
  name: database-secrets
type: Opaque
stringData:
  POSTGRES_USER: "postgres"
  POSTGRES_PASSWORD: "0000"
  POSTGRES_DB: "postgres"
```
NOw we can apply the above manifest to create the postgres database statefulset and service.
```bash
kubectl apply -f database.yaml
kubectl apply -f secret.yaml
```
let's check if the database pods are running or not.
```bash
kubectl get pods -n default
```
![alt text](materials/image-17.png)

our database pod is running successfully.

**Checking database connectivity from backend1 and backend2:**

Since our backend1 and backend2 are dependent on the postgres database, we need to check if they can connect to the database successfully before appliyng the migration.

```bash 
 kubectl exec -it deployment/backend1 -- nc postgres 5432 -vvv
```
![alt text](materials/image-18.png)

Let's see if the migrations are applied or not in the application. 

```bash
kubectl exec -it deployment/backend1 -- yarn migrate
```
![alt text](materials/image-19.png)
We can see that migrations are already applied and the database is ready to use.

## Checking the blog application
Let's check if our application is working or not.
in browser open `http://blog.local` and you should see the blog application running successfully.
![alt text](materials/image-13.png)
![alt text](materials/image-20.png)
![alt text](materials/image-21.png)
We can see that our blog application is running successfully and we can create users and blogs.


## SSL certification for Ingress
Why do we need SSL certification for ingress?
SSL certification is used to secure the communication between the client and the server. It encrypts the data being transmitted over the network, ensuring that it cannot be intercepted or tampered with by malicious actors
. In the context of Kubernetes ingress, SSL certification is used to secure the communication between the client and the ingress controller, which then routes the traffic to the appropriate services.


## In your master node run the following commands to install cert-manager:
```bash
openssl req -x509 -nodes -days 365   -newkey rsa:2048   -keyout tls.key   -out tls.crt   -subj "/CN=blog.local/O=three-tier"
```
2. copy the generated `tls.crt` and `tls.key` files to your local machine.

run 
```bash
cat tls.crt | base64 -w 0
```
copy the value and paste it in the `tls.crt` field of the `secret.yaml` file.

run 
```bash
cat tls.key | base64 -w 0
```
copy the value and paste it in the `tls.key` field of the `secret.yaml` file.

like following:
```yaml
apiVersion: v1
kind: Secret
metadata:
  name: my-tls
type: kubernetes.io/tls
data:
  tls.crt: LS0tLS1CRUdJTiBDRVJUSUZJQ0FURS0tLS0tCk1JSUROVE...... ><full certificate here> ............
  tls.key: LS0tLS1CRUdJTiBQUklWQVRFIEtFWS0tLS0tCk1JSUV2QU ........ <full key here> ........
```
We also need to update our ingress resource to use the TLS secret we created above.
```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: multi-path-ingress
  annotations:
    nginx.ingress.kubernetes.io/ssl-redirect: "true"

spec:
  tls:
    - hosts:
        - blog.local
```
update the ingress resource with the above code and apply the changes.
```bash
kubectl apply -f ingress-resource.yaml
kubectl apply -f secret.yaml
```
![alt text](materials/image-22.png)

After that we can check `https://blog.local` in the browser and we should see the blog application running with SSL certification.

![alt text](materials/image-23.png)

we can see our request are handled with https in network tab of the browser.

![alt text](materials/image-24.png)
![alt text](image.png)
![alt text](materials/image-25.png)