
# Running Node JS backend application
## Backend 1 
Backend 1 is a Node.js application that serves user authentication for Blog application. 

## Backend 2
Backend 2 is a Node.js application that serves the blog application. It have controller for blog, comment and user. 

### Architecture Diagram
```mermaid
flowchart TD
    subgraph Frontend
        FE[Frontend Application]
    end

    subgraph Backend1
        Auth["Authentication Service (Node.js)"]
    end

    subgraph Backend2
        BlogController["Blog Controller"]
        BlogService["Blog Service"]
        BlogModel["Blog Model"]

        CommentController["Comment Controller"]
        CommentService["Comment Service"]
        CommentModel["Comment Model"]

        UserController["User Controller"]
        UserService["User Service"]
        UserModel["User Model"]
    end

    subgraph Clerk
        ClerkService["Clerk (Auth Provider)"]
    end

    subgraph Database
        DB["PostgreSQL Database"]
    end

    %% Frontend interactions
    FE -->|Login/Signup| ClerkService
    FE -->|Authenticated API Requests| Auth

    FE -->|/Blog| BlogController
    BlogController --> BlogService
    BlogService --> BlogModel

    FE -->|/Comment| CommentController
    CommentController --> CommentService
    CommentService --> CommentModel

    FE -->|/User| UserController
    UserController --> UserService
    UserService --> UserModel

    %% Auth
    Auth -->|Verifies Clerk Token| ClerkService

    %% Models interact with DB
    BlogModel --> DB
    CommentModel --> DB
    UserModel --> DB

```
### Connecting to PostgreSQL running on VM 
- Install Postgresql on your VM Machine `sudo dnf  install postgresql`
- Start the PostgreSQL service `sudo systemctl start postgresql`
- Enable PostgreSQL to start on boot `sudo systemctl enable postgresql`
### create a database and user `fellowship`
- Switch to the postgres user `sudo -i -u postgres`
- Open the PostgreSQL prompt `psql`
- Create a database `CREATE DATABASE fellowship;`
- Create a user `CREATE USER fellowship_user WITH PASSWORD 'password';`
- Grant privileges to the user `GRANT ALL PRIVILEGES ON DATABASE fellowship TO fellowship_user

## Enable postgresql to listen on all interfaces 
- Edit the PostgreSQL configuration file `sudo nano /var/lib/pgsql/data/postgresql.conf`
- Find the line `listen_addresses = 'localhost'` and change it to `listen_addresses = '*'`
- Save and exit the file
- Edit the pg_hba.conf file `sudo nano /var/lib/pgsql/data/pg_hba.conf`
- Add the following line to allow connections from any IP address:
```
host    all             all  0.0.0.0/0               md5
```
![alt text](./materials/image.png)

- Restart the PostgreSQL service `sudo systemctl restart postgresql` and check the status `sudo systemctl status postgresql`

![alt text](./materials/psql.png)

### Update `.env.example` files in both backend directories
- Navigate to the `backend1` directory and copy the `.env.example` file to `.env`
- Update the `.env` file with the following values:

```c#
PORT=3000
DB_PORT=5432
DB_HOST=192.168.18.54 # Replace with your VM's IP address, make sure bridge connection is set up
DB_USER=fellowship
DB_PASSWORD=******* # Replace with your password
DB_NAME=fellowship
DB_CLIENT=pg
NODE_ENV=local
CLERK_PUBLISHABLE_KEY=pk_test_Zmx5******* # Replace with your Clerk publishable key
CLERK_SECRET_KEY=********* # Replace with your Clerk secret key
```
## apply database migrations 
- Navigate to the `backend1` directory and run the following command to apply migrations:

```bash
yarn migration:make
```
- This will create the necessary tables in the PostgreSQL database.

``` bash 
yarn migrate
```
this will apply the migrations to the database.

![alt text](./materials/migration.png)
### Running the Backend Applications
- Navigate to the `backend1` directory and run the following command to start the authentication service
```bash
yarn start
``` 
###  _follow same steps for backend2_ to apply migrations and start the blog service

# Java script fucntion Callback 
function callback are functions that are passed as arguments to other functions and are executed after a certain event or condition is met. They are commonly used in asynchronous programming to handle events or responses.
```javascript
function fetchData(args,callback_function) {
     handleData(args);
     callback_function();

}
```
# javascript promises 
Promises are objects that represent the eventual completion (or failure) of an asynchronous operation and its resulting value. They allow you to write cleaner, more manageable asynchronous code by avoiding callback hell.
```javascript
function fetchData(args) {
    return new Promise((resolve, reject) => {
        handleData(args);
        if (success) {
            resolve("Data fetched successfully");
        } else {
            reject("Error fetching data");
        }
    });
}
```

## Backend Application Code Explanation 
### Backend 1 - Authentication Service MVC Structure 
                    
### usercontroller.ts 
This file have two functions:
Add user and get user by id. where Add user is used to add user to the database and get user by id is used to get user details by id. 
![alt text](./materials/usercontroller.png)

## models/UserModel.ts 
This file defines the User model using knex.js ORM. It specifies the structure of the User table in the database.
![alt text](./materials/usermodel.png)

## routes/userRoutes.ts
![alt text](./materials/userroutes.png)
This file defines the routes for user-related operations. It maps the HTTP requests to the corresponding controller, It have Post and Get methods for user operations.

# Backend 2 - Blog Service MVC Structure 
## Controllers
Controllers are responsible for handling incoming requests, processing data, and returning responses, often by calling services. They act as intermediaries between the models and the views.

### blogController.ts
- getAllBlogs: Fetches all blogs from the database.
- getBlogById: Fetches a specific blog by its ID.
- createBlog: Creates a new blog entry in the database.
### CommentController.ts
- CreateComment: Adds a comment to a specific blog.
- GetCommentsForBlog: Fetches all comments for a specific blog.
![alt text](./materials/comment.png)
#### _Make sure the user is authenticated before creating a comment_

## Services
Services contain the business logic of the application. They interact with the models to perform operations and return
 1. **Blogservice.ts**: Contains methods for blog-related operations such as fetching all blogs, creating a new blog, and fetching a blog by ID.
  ![alt text](./materials/blog_service.png)
 2. **CommentService.ts**: Contains methods for comment-related operations such as adding a comment to a blog and fetching comments for a specific blog.
 ![alt text](./materials/comment_Service.png)

# Adding Logging to the Backend Application. with Winston
steps to add logging to the backend application using Winston:
1. **Install Winston**: Run the following command in both backend directories to install Winston:
```bash 
npm i winston
```
2. **Create a Logger Configuration File**: Create a new file named `logger.ts` in the `/src` directory of each backend application. This file will contain the configuration for Winston.
![alt text](./materials/logger.png)
3. **Configure Winston**: In the `logger.ts` file, configure Winston to log messages to both the console and a file. Here's an example configuration:
![alt text](./materials/winstonconfig.png) 
#### _combined.log_ is the file where all logs will be stored including info and error .

4. **Create a Middleware for Logging**: Create a new file named `loggingMiddleware.ts` in the `/src/middleware` directory of each backend application. This middleware will log incoming requests and responses.
```typescript
import { logger } from "../logger";
export const requestLogger = (req: any, res: any, next: any) => {
    logger.info(`${req.method} ${req.originalUrl} - ${req.ip}`);
    next();
};
```

5. **Use the Middleware**: In the `index.ts` file of each backend application, import and use the logging middleware:
```typescript
import { requestLogger } from './middlewares/requestLogger';
app.use(requestLogger);
```
![alt text](./materials/middlewareconfig.png)

6. **To configure error logging**, you can modify the `errorHandler.ts` file to log errors using Winston.
![alt text](./materials/ErrorHandeler.png)
Log file report
![alt text](./materials/loginfo.png)

7. **Log in Console** :
![alt text](./materials/loginconsole.png)

## Running Application 
![alt text](./materials/Runningapp.png)