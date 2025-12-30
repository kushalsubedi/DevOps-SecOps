## Docker Swarm 
Docker Swarm is a clustering and orchestration tool for Docker containers. It allows you to manage a cluster of Docker nodes as a single virtual system.
It provides features like load balancing, service discovery, and scaling of applications across multiple nodes.
It is built into Docker Engine and can be used to deploy and manage applications in a distributed environment.

## Architecture of Docker Swarm

![alt text](./materials/swarm.png)

## Starting a Swarm Cluster
**Initialize a Swarm Cluster**: To start a Swarm cluster, you need to initialize it on the manager node using the command:
```bash
 docker swarm init --advertise-addr 192.168.18.58
```
- `--advertise-addr` specifies the IP address that other nodes will use to connect to the manager node.
## What are manager and worker nodes?
- **Manager Node**: The node that manages the Swarm cluster, responsible for maintaining the state of the cluster, scheduling tasks, and managing services.
- **Worker Node**: The nodes that run the tasks assigned by the manager node. They do not have the ability to manage the cluster or schedule tasks.
- You can add worker nodes to the Swarm cluster using the command provided by the `docker swarm init` command output. For example:
```bash
docker swarm join --token SWMTKN-1-11024mxy1rip7u69zy9y4lxnukoxbmg89qiqsm63gen9d0jxr5-6kajnm9eo40a3y13onuq0ykz2 192.168.18.58:2377
```
- This command is run on the worker node to join it to the Swarm cluster.

- To leave the Swarm cluster, you can run the following command on the worker node
```bash 
docker swarm leave
```
- On server node, you can run the following command to remove the Swarm cluster
```bash
docker swarm leave --force
```
- List all nodes in the Swarm cluster using the command, on the manager node:
```bash
docker node ls
```
![alt text](./materials/list-nodes.png)

- Label nodes for specific tasks or roles using the command:
- 
```bash
docker node update --label-add role=worker <node-id>
```
```bash 
docker node update --label-add role=manager <node-id>
```
![alt text](./materials/label.png)
- To remove a label from a node, you can use the following command

```bash
docker node update --label-rm role <node-id>
```    
- deploy a service to the Swarm cluster using the command:
```bash
docker stack deploy -c docker-compose.yaml mystack
```
![alt text](./materials/stack-deploy.png)
 This command deploys the services defined in the `docker-compose.yaml` file to the 

- you can also deploy a service using the `docker service create` command. For example:
```bash
docker service create --name myservice --replicas 3 -p 80:80 nginx
```
This command creates a service named `myservice` with 3 replicas and maps port 80 of the host to port 80 of the container running the Nginx image.

After we deployed our stack, we can see the services running in the Swarm cluster using the command:
```bash
docker service ls
```
![alt text](./materials/service.png)

Also we can check our worker nodes using the command:
```bash
docker ps
``` 
In the end swarm also starts and run containers so on worker nodes you can see the containers running using `docker ps`

![alt text](./materials/worker-node.png)
In the figure you can see that the worker node is running the containers for the services defined in the `docker-compose.yaml` file. The containers are running with the specified number of replicas and are distributed across the worker nodes in the Swarm cluster.

After you successfully deployed your stack, you can access the services in your browser using masters node ip address and the port you specified in the `docker-compose.yaml` file. For example, if you specified port 80 for the frontend service, you can access it using `http://<manager-node-ip>:80`.

## Docker stack 
Docker stack allows you to deploy and manage multi-container applications using Docker Swarm. It uses a `docker-compose.yaml` file to define the services, networks, and volumes required for the application.

**Understanding docker-compose file**
```yml

services:
  frontend:
    image: kushalsubedi/node-frontend:v0.0.2
    ports:
      - "8090:80"
    networks:
      - my_overlay
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost/"]
      interval: 30s
      timeout: 10s
      retries: 3
    deploy:
      mode: replicated
      replicas: 2

      resources:
        limits:
          memory: 215M
          cpus: '0.5'
      placement:
        constraints:
          - node.labels.type != manager
      restart_policy:
        condition: on-failure

networks:
  my_overlay:
    external: true

```
1. In service section everything was similar to the docker-compose we used before. the change is in the `deploy` section.
2. The `deploy` section is used to define how the service should be deployed in the Swarm cluster.
3. `mode: replicated` specifies that the service should be deployed in replicated mode, meaning multiple instances of the service will be created. other option is `global` which means one instance of the service will be created on each node in the Swarm cluster.
4. `replicas: 2` specifies the number of replicas for the service. In this case, 2 replicas will be created.
5. `resources` section is used to define the resource limits for the service. In this case, the service is limited to 215MB of memory and 0.5 CPU.
6. `placement` section is used to define the placement constraints for the service. In this case, the service will not be deployed on nodes with the label `type=manager`.
7. `restart_policy` section is used to define the restart policy for the service. In this case, the service will be restarted on failure.

## Service Discovery
Docker Swarm provides built-in service discovery, allowing services to communicate with each other using their service names. For example, if you have a service named `myservice`, other services can access it using the URL `http://myservice:port`, where `port` is the port exposed by the service.

## Scaling Services
Docker swarm allows you to scale services up or down by changing the number of replicas. You can do this using the command:
```bash
docker service scale mystack_frontend=5
```
![alt text](./materials/scaling.png)

## Deployed application
You can access the deployed application in your browser using the manager node's IP address and the port
![alt text](./materials/app.png)