## Objective: Combine ConfigMap + Secret + RBAC into a deployment.
    Task:
    Deploy a pod that:
    Uses a ConfigMap for app settings
    Reads a database password from a Secret
    Uses a custom ServiceAccount with minimal permissions
    Submit:
    Deployment YAML
    Screenshot of pod logs showing both config and secret being read

## What is kubernetes Deployment ?
Kubernetes Deployment is a resource object in Kubernetes that provides declarative updates to applications. It allows to define the desired state of our application, such as the number of replicas, the container image to use, and other configurations. Kubernetes will then ensure that the current state matches the desired state by creating, updating, or deleting pods as necessary.

## How Config maps, Secrets and RABC work together in a deployment
**Configs Map** : Config maps are used to store non-sensitive data and configs in key value pairs. For example we can use config maps to store and pass non sensitive `.env` files to our pods. Config maps can be used as mounted volume in pods so wehenever we change the config map, pod will automatically get the updated config. 

Let us create a config map for our nginx-deployment. 
```yml
apiVersion: v1
kind: ConfigMap
metadata:
  name: nginx-config
data:
  APP_MODE: "production"
  FEATURE_X_ENABLED: "true"
  MAX_CONNECTIONS: "100"
  LOG_LEVEL: "info"
```
We can apply this config map using kubectl command:
```bash
kubectl apply -f configmap.yaml
```
![alt text](materials/image.png)
Here we can see that config map is created successfully.

We can view the config map data by using the command:
```bash
kubectl get configmap nginx-config -o yaml
```
![alt text](materials/image-1.png)
Here we can see that the configs data are stored in key value pairs.

We can edit the config map using the command:
```bash
kubectl edit configmap nginx-config
```
![alt text](materials/image-2.png)
But the edited config will be lost when the pod is restarted. or the deployment is updated. so it is better  to use config maps as mounted volumes in pods.

**Secrets** : Secrets are used to store sensitive data such as passwords, tokens, and keys. They are similar to config maps but are specifically designed for sensitive information. Secrets can be created from literal values, files, or directories. They can also be mounted as volumes in pods or used as environment variables.
Let us create a secret for our database password.
```yml
apiVersion: v1
kind: Secret
metadata:
  name: db-secret
type: Opaque
stringData:
  DB_PASSWORD: mysecret123
```
We can apply this secret using kubectl command :
```bash
kubectl apply -f secret.yaml
```
![alt text](materials/image-3.png)
We can also view the Secrets data by using kubectl get command:
```bash 
kubectl get secret db-secret -o yaml
```
but while creating this kind of secrets, we need to manually provide data in base64 encoded format. So it is better to use `stringData` field to create secrets from literal values.
![alt text](materials/image-4.png)
![alt text](materials/image-5.png)

**Service Accounts** : Service accounts are used to provide an identity for pods to interact with the Kubernetes API. They are used to authenticate and authorize pods to access Kubernetes resources. Service accounts can be created and managed using kubectl commands. By default, Kubernetes creates a default service account in each namespace.
![alt text](materials/image-6.png)

**Role Based Access Control (RBAC)** : RBAC is a method of giving fine-grained access control to Kubernetes resources. It allows us to define roles and permissions for users, groups, and service accounts. RBAC is used to restrict access to resources based on the principle of least privilege. 
Let us create a custom ServiceAccount with .

```yml
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: nginx-role
rules:
  - apiGroups: [""]
    resources: ["pods"]
    verbs: ["get"]
```
we need to bind this role to a service account so that it can access the pods. 
```yml
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: nginx-rolebinding
subjects:
  - kind: ServiceAccount
    name: nginx-sa
roleRef:
  kind: Role
  name: nginx-role
  apiGroup: rbac.authorization.k8s.io
```

We have passed the service account in subjects field and the role in roleRef field.

![alt text](materials/image-7.png)

we can see that our secrets, config maps are attached to the deployment and we can see the values in the pod env.

### Showing the values being read in pod logs. 
to show the values being read in pod logs we can add following command in the nginx deployment container command section:
```yml
    command: ["/bin/sh", "-c"]
    args:
      - echo "ENV VARS:"; env;
        echo "Contents of /etc/secrets/password:"; cat /etc/secrets/password;
        echo "Contents of /etc/config/APP_MODE:"; cat /etc/config/APP_MODE;
        echo "Sleeping forever...";
        sleep 3600
```
![alt text](materials/image-8.png)
![alt text](materials/image-10.png)
## Other important notes
**rollout** : rollout command is used to manage the deployment of applications in Kubernetes. It allows us to view the status of deployments, pause and resume deployments, and rollback to previous versions.
```bash
kubectl rollout status deployment/nginx-deployment
```
![alt text](materials/image-9.png) 

```mermaid

flowchart TD
 subgraph subGraph0["Namespace: kushal-practical"]
        ConfigMap["ConfigMap: nginx-config"]
        Secret["Secret: db-secret"]
        SA["ServiceAccount: nginx-sa"]
        Role["Role: nginx-role"]
        RB["RoleBinding: nginx-rolebinding"]
        Deploy["Deployment: nginx-deployment"]
        Pod1(("Pod 1"))
        Pod2(("Pod 2"))
  end
    Deploy --> Pod1 & Pod2
    Pod1 --> ConfigMap & Secret & SA
    Pod2 --> ConfigMap & Secret & SA
    SA --> RB
    RB --> Role
    Role --> Pods["Pods"]
```
