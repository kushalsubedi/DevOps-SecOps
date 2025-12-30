## Pod lifecycle

```mermaid 
graph TD;
    A[Pending] --> B[Running];
    B --> C[Succeeded];
    B --> D[Failed];
    B --> E[CrashLoopBackOff];
    D --> F[Terminating];
    C --> F[Terminating];
    E --> F[Terminating];
```


Pod lifecycle are the various stage a pod goes through from creation to deletion. The major lifecycle states of a pod are:
- Pending: The pod has been accepted by the Kubernetes system, but one or more of the containers has not been started yet. This can happen if the pod is waiting for resources to be allocated or if the pod is waiting for a node to be assigned.
- Running: The pod has been bound to a node, and all of the containers in the pod have been started. The pod is actively running and performing its intended function.
- Succeeded: All containers in the pod have terminated successfully, and the pod has completed its execution. The pod will not be restarted.
- Failed: At least one container in the pod has terminated with a failure, and the pod will not be restarted.

## Simulating pod lifecycle states
we can simulate different pod lifecycle states by creating pods with specific configurations that lead to those states. Here are examples of how to create pods in each of the mentioned states:

### pending pod 

Pending pod is a pod that has been accepted by the Kubernetes system but has not yet been scheduled to run on a node. This can happen for various reasons, such as insufficient resources or unsatisfiable scheduling constraints.

for pending pod we can create a pod with a node selector that does not match any existing nodes or set unsatisfiable resources.
![alt text](materials/image100.png)
```yml
apiVersion: v1
kind: Pod
metadata:
  name: pending-pod
spec:
  nodeSelector:
    non-existent: "true"  
  containers:
  - name: nginx
    materials/image: nginx
```
### Running pod
Running pod is a pod that is currently active and executing its containers.

for running pod we can create a simple pod with nginx materials/image.
```yml
apiVersion: v1
kind: Pod
metadata:
  name: running-pod
  namespace: kushal-practical
spec:
  containers:
  - name: nginx    
  - materials/image: nginx
```
![alt text](materials/image101.png)

### Succeeded pod
a succed pod is a pod that has completed its execution successfully. We can create a pod that runs a command and exits successfully.
```yml
apiVersion: v1
kind: Pod
metadata:
  name: succeeded-pod
  namespace: kushal-practical
spec:
  containers:
  - name: success-container
    materials/image: busybox
    command: ["sh", "-c", "echo 'This pod has succeeded'; exit 0"]
  restartPolicy: Never
```
![alt text](materials/image102.png)

### terminating pod
a terminating pod is a pod that is in the process of being deleted. 
we can terminate a pod by deleting it using the kubectl delete command.
```bash
kubectl delete pod succeeded-pod
```
![alt text](materials/image103.png)

### crashLoopBackOff pod 
a CrashLoopBackOff pod is a pod that is repeatedly crashing and restarting. We can create a pod that runs a command that fails repeatedly using restart always policy.
![alt text](materials/image104.png)
![alt text](materials/image105.png)
```yml
apiVersion: v1
kind: Pod
metadata:
  name: crashloopbackoff-pod
  namespace: kushal-practical
spec:
  containers:
  - name: busybox
    materials/image: busybox
    command: ["sh", "-c", "exit 1"]
  restartPolicy: Always
```
## Creating replicaset to spin 4 pods
replica set is a k8s resource that ensures a specified number of pod replicas are running at any given time. it is used to maintain the desired state of the application by automatically scaling the number of pods up or down based on the defined specifications.
we can create a replica set that manages 4 replicas of a pod running nginx.
```yml
apiVersion: apps/v1
kind: ReplicaSet
metadata:
  name: nginx-replicaset
spec:
  replicas: 4
  selector:
    matchLabels:
      app: nginx-demo
  template:
    metadata:
      labels:
        app: nginx-demo
    spec:
      containers:
      - name: nginx
        materials/image: nginx

```
Viewing the pods created by the replica set:
```bash
kubectl get pods -l app=nginx-demo
```
![alt text](materials/image106.png)

After deleting some pods we can see that the replica set is automatically creating new pods to maintain the desired state of 4 replicas.

![alt text](materials/image107.png)
![alt text](materials/image108.png)

**What happen after deletion**
after we delete the 1 pod of replicaset the replica set will automatically create a new pod to maintain the desired state of 4 replicas. This is because the replica set continuously monitors the number of pods and ensures that the specified number of replicas is always running.

**How does Replicaset identify which pod is “missing” ?**
replica set use label selectors to identify the pods that are missing or need to be created. When a pod is deleted, the replica set checks the current state of the pods and compares it with the desired state defined in the replica set specification. If it finds that the number of running pods is less than the desired number, it creates a new pod to fill the gap.

**Manually change the label of one pod to not match the selector. Does ReplicaSet fix it ?**
to manually change the label of one pod to not match the selector, we can use the following command:
```bash
kubectl label pod <pod-name> app=nginx-demo-2 --overwrite
```
![alt text](materials/image109.png)
after we manually change the label of one pod the label changed pod is treated as a standalone pod and is no longer managed by the replica set. The replica set will not fix it or create a new pod to match the selector. It will continue to manage the other pods that match the selector., but the replicaset will create a new pod to maintain the desired state of 4 replicas. so we can see total of 5 pods running.
![alt text](materials/image110.png)

## Create a rollback deployment
rollbacks in k8s are used to revert a deployment to a previous version in case of issues or failures. This allows us to quickly restore the application to a known good state without having to manually recreate the previous configuration.

To simulate a rollback scenario let us create a deployment file with initial version
```yml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: nginx-deploy
spec:
  replicas: 2
  selector:
    matchLabels:
      app: nginx-app
  template:
    metadata:
      labels:
        app: nginx-app
    spec:
      containers:
      - name: nginx
        materials/image: nginx:1.19
```
next apply the deployment using the command:
```bash
kubectl apply -f rollback.yaml
```
**Now** rollout the deployment to see the current state:
```bash
kubectl rollout status deployment nginx-deploy
```
![alt text](materials/image111.png)

Let us set nginx materials/image tag to 1.25 manually
 
![alt text](materials/image112.png)

now rollout the deployment to see the current state and check the materials/image version of the pods 

![alt text](materials/image113.png)
```bash
kubectl rollout undo deployment nginx-deploy
```
now Let us perform rollout undo to revert the deployment to the previous state

![alt text](materials/image.png)

We can see that our materials/image version is reverted to 1.19


