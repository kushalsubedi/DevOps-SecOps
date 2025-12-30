## What is Docker ?
Docker is a platform that allows us to automate the deployment of applications inside lightweight, portable containers. These containers can run on any system that has Docker installed, ensuring consistency across different environments.

## Docker vs Virtual Machines
| Feature | Docker | Virtual Machines |
|---------|--------|-----------------|
| Isolation | Process-level isolation | Hardware-level isolation |
| Performance | Lightweight, fast startup | Heavyweight, slower startup |
| Resource Usage | Shares OS kernel | Requires full OS |    
| Portability | Highly portable across systems | Less portable, requires hypervisor |

## Installing Docker in Fedora and 
1. **Update the system**:
```shell 
    sudo dnf update -y
``` 
2. **Install Docker**:
```shell
    sudo dnf install -y docker
```
3. **Start and enable Docker service**:
```shell

    sudo systemctl start docker
    sudo systemctl enable docker
```
4. **Add your user to the Docker group**: this allows you to run Docker commands without `sudo`.

```shell
    sudo usermod -aG docker $USER
    newgrp docker
```
5. **Verify Docker installation**:
```shell
    docker --version
```
6. **Run the hello-world image to test Docker**:
```shell
    docker run hello-world
```
## Docker Architecture 

```mermaid 
graph TD;
    A[Docker Client] -->|Commands-api| B[Docker Daemon];
    B --> C[Docker Images];
    B --> D[Docker Containers];
    B --> E[Docker Volumes];
    B --> F[Docker Networks];
    C --> G[Docker Registry];
    G --> H[Docker Hub];
```
## Docker basic Commands
| Command | Description |
|---------|-------------|
| `docker run` | Run a container from an image |
| `docker ps` | List running containers |    
| `docker ps -a` | List all containers (running and stopped) |
| `docker images` | List all Docker images |
| `docker rmi` | Remove a Docker image |
| `docker rm` | Remove a Docker container |
| `docker exec` | Execute a command in a running container |
| `docker logs` | View logs of a container |
| `docker build` | Build a Docker image from a Dockerfile |
| `docker pull` | Download an image from a registry |
| `docker push` | Upload an image to a registry |
| `docker inspect` | View detailed information about a container or image |
| `docker stats` | Display resource usage statistics for containers |

## Creating account in Docker Hub
1. Go to [Docker Hub](https://hub.docker.com).
2. Click on "Sign Up" and fill in the required details to create an account or just sign in if you already have an account
![alt text](./materials/dockerhub.png)
## Docker image that prints "hello class" and exits
1. Create a file named `Dockerfile` with the following content:
    ```dockerfile
    FROM busybox
    ENTRYPOINT ["echo", "hello class"]
    ```
2. Build the Docker image using the command:
    ```shell
    docker build -t hello-class .
    ```
3. Verify the image is created by running:
    ```shell
    docker images
    ```
4. Run the image to see the output:
    ```shell
    docker run hello-class
    ```
![alt text](./materials/build.png)
![alt text](./materials/run.png)

## Downloading redis docker image and inspecting it
1. Pull the Redis image using the command:
```shell
   docker pull docker.io/redis:6.0-bookworm
   ```
2. Inspect the image to find out the commands used to create it:
```shell
   docker inspect redis:6.0-bookworm
   ```
3. Export the image to a tar file:
```shell
   docker save -o redis-image.tar redis:6.0-bookworm
```    
![alt text](./materials/redis-download.png)

```bash
docker inspect --format='{{json .Config.Cmd}}' redis:6.0-bookworm

["redis-server"]
```
![alt text](./materials/redis-inspect.png)

![alt text](./materials/redis-tar.png)

## Running the Redis container and checking resource usage
1. Run the Redis container:
 ```shell
   docker run -d --name redis-container redis:6.0-bookworm
```
![alt text](./materials/redis-container.png)

2. Check the CPU and memory usage of the container using:
```shell
   docker stats redis-container
```
![alt text](./materials/resource-usage.png)

3. Limit the CPU and memory usage when running the container:
    - . Run the Redis container with resource limits:
    ```shell
       docker run -d --name redis-limited --memory="256m" --cpus="1" redis:6.0-bookworm
    ```
![alt text](./materials/resource-limit.png)
4. Check the resource limits applied:
```shell
   docker inspect redis-limited --format='{{json .HostConfig.Memory}}'
   docker exec redis-limited cat /sys/fs/cgroup/cpu.max
```
![alt text](./materials/memory.png)
![alt text](./materials/cpu-limit.png)

## Docker volume creation and usage 
1. Create a new Docker volume:
```shell
   docker volume create volume-kushal
```
![alt text](./materials/volume.png)

2. Create a container using BusyBox that uses this volume:
```shell
   docker run -d --name container-kushal --network none -v volume-kushal:/data kushal-image sh -c "echo 'This is my assignment' | tee /data/assignment.txt"
```
![alt text](./materials/write-file.png)
3. Verify the content of `/data/assignment.txt`:
```shell
docker run --rm -it -v volume-kushal:/data kushal-image sh
```
![alt text](./materials/cat-content.png)

**Content of docker volume data in local machine**

![alt text](./materials/local-data.png)

4. Delete the volume and containers created in this assignment:
```shell
   docker rm $(docker ps -aq) # make sure that their are no other containers that you want to keep
   docker volume rm volume-kushal
   docker rmi kushal-image busybox redis:6.0-bookworm hello-class 
``` 
