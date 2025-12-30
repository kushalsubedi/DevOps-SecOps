## 1. Write multi-stage Dockerfiles for the full-stack application that you built in previous classes and apply the following optimizations 

- Use a light base image
- Use `.dockerignore`
- Reorder Dockerfile instructions to leverage caching
- Clean up unnecessary files

### Writing Multi-Stage Dockerfile for Frontend React Application
**base stage**: This stage installs the dependencies using a lightweight Node.js image.
```dockerfile
# -------- Stage 1: Base build, only deps --------
FROM node:18-alpine AS base

WORKDIR /app

COPY package*.json ./
COPY yarn.lock ./

RUN yarn install --frozen-lockfile
```
**builder stage**: 

This stage builds the React application using the dependencies installed in the base stage.
```dockerfile

# -------- Stage 2: Dist build, create dist folder --------
FROM node:18-alpine AS builder

WORKDIR /app

COPY --from=base /app/node_modules ./node_modules
COPY . .

RUN yarn build
```
**production stage**: This stage serves the built application using a lightweight web server.
```dockerfile

# -------- Stage 3: Production (use dist folder from above build) --------
FROM nginx:stable-alpine3.21-perl AS production

RUN rm /etc/nginx/conf.d/default.conf
COPY nginx.conf /etc/nginx/conf.d/default.conf

COPY --from=builder /app/dist /usr/share/nginx/html
EXPOSE 80
ENTRYPOINT ["nginx", "-g", "daemon off;"]
``` 
### Writing Multi-Stage Dockerfile for Backend Node.js Application
**base stage**: This stage installs the dependencies using a lightweight Node.js image.
```dockerfile
# -------- Stage 1: Base --------
FROM node:18-alpine AS base

WORKDIR /app

COPY package*.json ./
COPY yarn.lock ./
RUN yarn install --frozen-lockfile
```
**runner stage**: This stage runs the Node.js application using the dependencies installed in the base stage.
```dockerfile
FROM node:18-alpine AS runner

WORKDIR /app

ENV NODE_ENV=production

COPY --from=base /app/node_modules ./node_modules
COPY --from=base /app/package.json ./package.json
COPY --from=base /app/yarn.lock ./yarn.lock
COPY ./ ./
COPY entrypoint.sh ./entrypoint.sh
RUN chmod +x ./entrypoint.sh

EXPOSE 3000

ENTRYPOINT ["sh", "./entrypoint.sh"]
``` 
**entrypoint.sh**: This script is used to start the Node.js application.
```bash
#!/bin/sh

if [ -f .env ]; then
  echo "loading Environment variables from .env"
  export $(grep -v '^#' .env | xargs)
fi

echo "...waiting for Db on ... $DB_HOST:$DB_PORT..."

until nc -z "$DB_HOST" "$DB_PORT"; do
  sleep 1
done

echo "db is ready!"

echo "Running migrations..."
yarn migrate

echo "Starting the server..."
yarn start
``` 
### Use of `.dockerignore`
A `.dockerignore` file is used to exclude files and directories from being copied into the docker image. This helps reduce the image size and speeds up the build process.

![alt text](./materials/dockerignore.png)

### Reordering Dockerfile Instructions to Leverage Caching
In this stage, we are building a specific layer as a target for caching. This allows Docker to cache the layer and reuse it in subsequent builds, which speeds up the build process.
```dockerfile
build --target=production -t fe-node:0.0.1
```
![alt text](./materials/cache.png)

### cleaning up unnecessary files
In the multi-stage Dockerfile, we ensure that only the necessary files are copied to the final image. This is done by using the `COPY` command to copy only the required files and directories
![alt text](./materials/copy-clean.png)

## 2. pushing image to dockerhub 
- Login to DockerHub
```bash
docker login -u username -p <create a token from DockerHub>
```
- create a repo on DockerHub
![alt text](./materials/repo.png)
- tag your image as `username/repo:tag`
```bash
docker tag fe-node:0.0.1 kushalsubedi/node-frontend:v0.0.1
```

![alt text](./materials/tag-image.png)
- push your image to DockerHub

![alt text](./materials/push.png)
```bash 
 docker push kushalsubedi/node-frontend:v0.0.1
```
![alt text](./materials/docker-hub.png)

![alt text](./materials/all-repo.png)

**[Docker Hub](https://hub.docker.com/repositories/kushalsubedi)** Find my Images here

### running application in Host machine without host network
- create a bridge network
```bash
docker network create --driver bridge fellow
```    
- Add your containers to the bridge network

![alt text](./materials/network.png)
![alt text](./materials/all-images.png)

in this setup port forwarding is used to access the applications running in containers to access them in host. By default port forwarding uses bridge network, which allows containers to communicate with each other and the host machine.

![alt text](./materials/application.png)
![alt text](./materials/running-app.png)


### issues that i have faced while orchestrating multiple containers for my application
1. **multiple builds**: I  had to build the FE and BE images separately, which was time-consuming.

2. **connecting db from host to docker**: I face issue to connect db inside container, I tried using `host.docker.internal` but it didn't work. I had to use the IP address of the docker to connect to the database. additionally, I had to make sure my database from Host is accessible from the container.


3. **Connecting frontend and backend**: I had to make sure that the frontend is able to communicate with the backend. I had to use the IP address of the backend container in the frontend code. 

4. **Repititive tasks**: I had to repeat the same steps for both frontend and backend, which was tedious.

## Conventions I followed 
- I used Entrypoint script to start the Node.js application, which allows me to run migrations and start the server in a single command.

- I later started my containers with name so that i can easily manage them. 
![alt text](./materials/named-container.png)
- I used a bridge network to connect my containers, which allows them to communicate with each other and the host machine.
- While building multistage i tried to lower the number of layers in the final image, which helps to reduce the image size and speeds up the build process.