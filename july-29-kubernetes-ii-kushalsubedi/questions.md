## Part1
### Objective: Combine ConfigMap + Secret + RBAC into a deployment.

#### Task:

1. Deploy a pod that:
   - Uses a ConfigMap for app settings
   - Reads a database password from a Secret
   - Uses a custom ServiceAccount with minimal permissions

#### Submit: 
1. Deployment YAML
2. Screenshot of pod logs showing both config and secret being read
#### DEADLINE: July 30, 9 AM


## Part2
1. Create a pod to demonstrate all the major lifecycle phases
   - Pending
   - Running
   - Succeeded/Failed
   - Terminating
   - CrashLoopBackOff(Bonus)
2. Create a ReplicaSet with 4 replicas and simulate failure recovery
   - Define YAML to launch 4 nginx pods
   - Manually delete one pod
   - Observe and verify auto-creation
#### Questions:
- What happened after deletion ?
- How does Replicaset identify which pod is “missing” ?
### Challenge 
  - Manually change the label of one pod to not match the selector. Does ReplicaSet fix it ?
3. Deploy an app, update it, then rollback
   - Create a deployment with 2 replicas using nginx:1.19
   - Update image to nginx:1.25
   - Perform a rollback to the previous version
### Challenge:
  - Try updating the deployment to a non-existent image (nginx:doesnotexist) and recover using rollback
4. Ensure a logging container runs on all nodes
   - Create a DaemonSet with a BusyBox container that prints hostname every 15 seconds
#### Questions:
- Are the pod names and nodes different ?
- How many pods are running vs number of nodes ?
### Challenge:
  - What happens if you delete one DaemonSet pod manually ?
#### Submission Guidelines:
1. YAML files (for applicable resources)
2. Commands used
3. Observations from different commands that you used, kubectl describe, logs .get ….

#### Free Kubernetes Playgrounds:
- https://kodekloud.com/public-playgrounds?ref=kodekloud.com
- https://labs.play-with-k8s.com/
- https://killercoda.com/playgrounds/scenario/kubernetes
#### DEADLINE: July 31, 9 AM
