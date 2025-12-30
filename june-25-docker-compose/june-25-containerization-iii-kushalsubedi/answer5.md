## Monitoring Docker containers logs 
To monitor the logs of your Docker containers, you can use the `docker logs` command. This command allows you to view the output of a container's standard output and standard error streams.

## Configuring Docker Compose for Monitoring
![alt text](./materials/doozle-compose.png)
Add doozle service to your `docker-compose.yml` file:
```yaml
  dozzle:
    image: amir20/dozzle:latest
    volumes:
      - /var/run/docker.sock:/var/run/docker.sock
    ports:
      - 8888:8080
    environment:
      - DOZZLE_ENABLE_ACTIONS=true
      - DOZZLE_ENABLE_SHELL=true
    networks:
      - fellow_bridge
```

Here we are using a tool called __Doozle__ to monitor the logs of our docker containers. doozle is a web-based tool that provides a user-friendly interface for viewing and managing Docker container logs.
[Doozle](https://dozzle.dev/)

Doozle can be run as a Docker container itself, and it provides a web interface to view logs from multiple containers in real-time. 
![alt text](./materials/home-screen.png)
watching realtime logs of your containers.
- click on the container name to view its logs

![alt text](./materials/doozle.png)
It also provide memory and CPU usage of the container, which can be useful for monitoring the performance of containers.
![alt text](./materials/more-log.png)
realtime logs of the frontend container.
![alt text](./materials/fe-log.png)