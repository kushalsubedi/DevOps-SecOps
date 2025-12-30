## Q1. Taint and Tolerations 
### Taint 
Taint in K8s is a way to mark a node so that no pods can be scheduled on that node unless they have tolerations that match the taint. Taint is useful when we wanr to prevent pods from being schedule on certain nodes, if i want pods to only schedule on dev then i can taint the prod nodes with `env=prod:NoSchedule` so that no pods can be scheduled on prod nodes unless they have tolerations for that taint.

creating a taint on a node can be done using the following command:
```bash
kubectl taint nodes <node-name> env=prod:NoSchedule
```
![alt text](materials/image.png)

Now create a no toleration pod 
```yml
apiVersion: v1
kind: Pod
metadata:
  name: no-toleration-pod
spec:
  containers:
  - name: nginx
    materials/image: nginx
```
and apply the pod 
![alt text](materials/image-1.png)
We can see the pod is pending and is not scheduled on the node
![alt text](materials/image-2.png)
It is pending till.
While describing the pod we can see that it is not scheduled due to the taint on the node.
```bash
kubectl describe pod no-toleration-pod
```    
 
![alt text](materials/image-3.png)
**Creating Taint toleration pod**

```yml
apiVersion: v1
kind: Pod
metadata:
  name: with-toleration-pod
spec:
  tolerations:
  - key: "env"
    operator: "Equal"
    value: "prod"
    effect: "NoSchedule"
  containers:
  - name: nginx
    materials/image: nginx
```

![alt text](materials/image-4.png)

we can see that the pod with toleration is running on the taint node. because it has the toleration for the taint on the node.
```bash
kubectl describe pod with-toleration-pod
```
![alt text](materials/image-5.png)

we can see that the pod is scheduled on the node with the taint and it is running.

![alt text](materials/image-6.png)

At last let's untaint our node so that no taint is left on the node.
```bash
kubectl taint nodes worker1 env=prod:NoSchedule-
```
![alt text](materials/image-7.png)

## Q2. Resource Allocation

Resource allocation in k8s is the process of creating a limit on the resources that can be used by a pod or a namespace. This is done to ensure that the pods do not consume more resources than they are allowed to and to prevent resource starvation for other pods.

**Create a dev namespace**
```bash
kubectl create namespace dev
```
![alt text](materials/image-8.png)

Now create a resource quota and limit range for the dev namespace.

```yaml
apiVersion: v1
kind: ResourceQuota
metadata:
  name: dev-quota
  namespace: dev
spec:
  hard:
    pods: "2"
    requests.cpu: "500m"
    requests.memory: "512Mi"
    limits.cpu: "1"
    limits.memory: "1Gi"
```
![alt text](materials/image-9.png)

Now create a limit range for the dev namespace.

```yaml

apiVersion: v1
kind: LimitRange
metadata:
  name: dev-limit
  namespace: dev
spec:
  limits:
  - default:
      cpu: "300m"
      memory: "256Mi"
    defaultRequest:
      cpu: "200m"
      memory: "128Mi"
    type: Container

```
![alt text](materials/image-10.png)
Now create a pod without explicit resources in the config. 
```yaml
apiVersion: v1
kind: Pod
metadata:
  name: default-res-pod
  namespace: dev
spec:
  containers:
  - name: nginx
    materials/image: nginx
```
![alt text](materials/image-11.png)

describe the pod to see the resources allocated to it.
```bash
kubectl describe pod default-res-pod -n dev
```

![alt text](materials/image-12.png)

we can see the pod have default resources allocated to it as per the limit range we created.
Now create a pod with explicit resources in the config.
```yaml
apiVersion: v1
kind: Pod
metadata:
  name: explicit-res-pod
  namespace: dev
spec:
  containers:
  - name: nginx
    materials/image: nginx
    resources:
      requests:
        cpu: "200m"
        memory: "128Mi"
      limits:
        cpu: "500m"
        memory: "512Mi"
```
![alt text](materials/image-13.png)
NOw observe the pod to see the resources allocated to it.
```bash
kubectl describe pod explicit-res-pod -n dev
```

![alt text](materials/image-14.png)
Now try to add 1 more pod to the dev namespace.

![alt text](materials/image-15.png)
We can see the limit exceeded error because we have already reached the limit of 2 pods in the dev namespace. it have also exceeded the cpu and memory limits as well.

## Q3. PV, PVC and Storage Class
Persistent Volumes (PV) and Persistent Volume Claims (PVC) are used in Kubernetes to manage storage resources. A PV is a piece of storage in the cluster that has been provisioned by an administrator, while a PVC is a request for storage by a user.
a storage class is a way of defining different types of storage in k8s. it is used to dynamically provision PVs when a PVC is created.

**Check for storage class** 
![alt text](materials/image-16.png)
Since we donot have a storage class we need to create a storage class first.
```yaml
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: local-path
  annotations:
    storageclass.kubernetes.io/is-default-class: "true"
provisioner: rancher.io/local-path
reclaimPolicy: Delete
volumeBindingMode: WaitForFirstConsumer
```
We also need a local path provisioner to create a PV dynamically so use rancher. you can install it using the following command.
```bash
kubectl apply -f https://raw.githubusercontent.com/rancher/local-path-provisioner/master/deploy/local-path-storage.yaml
```
now apply the storage class.
```bash
kubectl apply -f storageclass.yaml
```
![alt text](materials/image-17.png)
![alt text](materials/image-18.png)

NOw create a PVC using the storage class we created.
```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: mypvc
spec:
  accessModes:
    - ReadWriteOnce
  resources:
    requests:
      storage: 1Gi
    storageClassName: local-path
```
![alt text](materials/image-19.png)

After creating pvc we can create a pod that writes data to the pvc.
```yaml
apiVersion: v1
kind: Pod
metadata:
  name: pvc-pod
spec:
  containers:
  - name: busybox
    materials/image: busybox
    command: ["sh", "-c", "echo Hello World > /data/test.txt && sleep 3600"]
    volumeMounts:
    - mountPath: /data
      name: my-volume
  volumes:
  - name: my-volume
    persistentVolumeClaim:
      claimName: mypvc
```

