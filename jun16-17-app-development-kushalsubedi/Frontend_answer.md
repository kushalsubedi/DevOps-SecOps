# Frontend Documentation 

## DOM 
The DOM (Document Object Model) is a programming interface for web documents. It represents the structure of a document as a tree of objects, allowing scripts to manipulate the content, structure, and style of a document dynamically.
![DOM TREE](./materials/dom.png)

## React 
React is a JavaScript library for building user interfaces. It allows developers to create large web applications that can change data without reloading the page. React uses a component-based architecture, where each component is a self-contained module that can manage its own state and render UI elements.

## Structure of a React App

| Folder/File | Description |
| --- | --- |
| `public/` | Contains static files like `index.html`, images, and other assets. |
| `src/` | Contains the source code of the application, including components, styles, and tests. |
| `src/index.js` | The entry point of the React application, where the root component is rendered. |
| `src/App.js` | The main application component that serves as the root of the component tree. |
| `src/components/` | Contains reusable components that can be used throughout the application. |
| `src/styles/` | Contains CSS or styled components for styling the application. |
| `src/tests/` | Contains test files for components and application logic. |
| `package.json` | Contains metadata about the project, including dependencies, scripts, and configurations. |
| `node_modules/` | Contains all the installed npm packages and dependencies required for the application. |

## vite 
Vite is a modern build tool that provides a fast development environment for web applications. It uses native ES modules in the browser for development, which allows for instant module reloading and faster builds. Vite also supports features like hot module replacement (HMR), which enables developers to see changes in real-time without refreshing the page.

## Documentation OF our Application [](./code/frontend/)

|
File/Folder | Description |
| --- | --- |
| `src/` | Contains the source code of the application. |
| `src/assets/` | Contains static assets like images and icons. |
|`src/pages`|  Contains the main pages of the application, such as AllBlogs, CompleteSignin, CreateBlog, Editor, and Single Blog. |
|`src/hooks`| Contains custom hook `useBlogData.tsx` |
|`main.tsx`| The entry point of the application, where the root component is rendered. It also sets up the router and global styles. |
|`App.tsx`| The main application component that serves as the root of the component tree. It includes the router and global styles. |
|`vite.config.ts`| Configuration file for Vite, specifying the build and development settings. |
|`package.json`| Contains metadata about the project, including dependencies, scripts, and configurations. |
|`tsconfig.json`| TypeScript configuration file that specifies the compiler options and project settings. |


![alt text](./materials/application.png)

## Application Flow
```mermaid
graph TD
    A["fa:fa-user" User]
    A --> D[All Blogs Page - /]
    C[Clerk Auth API]

    D --> E[Fetch Blogs]
    E --> F[Display Blog List]
    F --> G[Click on a Blog]
    G --> H[singleblog /blogs/:id   ]
    G --> J[Show Blog + Comments]
    J -- Authenticated user --> K[Add Comment]
    F --> L[Click Create Blog]
    L -->C
    C --> Z[Authentication via Clerk]
    Z --> M

    L -- authenticated user --> M[Create Blog - /blog/create]
    M --> N[Create button]
    N --> O[(Save to Database)]
```

# Components 
Components are defined in the Pages folder, which contains the AllBlogs,CompleteSignin, CreateBlog, Editor, and Single Blog components. Each component is responsible for rendering a specific part of the application and managing its own state and behavior. <br>
**AllBlogs.tsx**: 
- Fetches blog data using a custom hook useAllBlogs
- Displays a header with app title and a button to create a new blog.
- Shows a loading indicator or error message if needed.
```typescript
const AllBlogs: React.FC = () => {
    const { blogs, loading, error } = useAllBlogs();
```
**CompleteSignin.tsx**:
CompleteSignin components is responsible for handeling user-signin using Clerk. it also provide user to register by providing first and last name. 
![alt text](./materials/clerk.png)

**CreateBlog.tsx** : Create Blog component is responsible for creating a new blog post. It includes a form with fields for the title, content.
![alt text](./materials/createblog.png)

**Editor.tsx**:
Editor component is responsible for rendering the text editor for creating and editing blog posts. It uses the

**SingleBlog.tsx**:
singleBlog component is responsible for displaying a single blog post. It fetches the blog data based on the ID from the URL parameters and renders. 

## Hooks 
In this Application `useBlogData.tsx` is a custom hook that fetches blog data from the backend API. It uses the `useState` and `useEffect` hooks to manage the state of the blog data and handle side effects like fetching data when the component is loading. 
![alt text](./materials/hook.png)

## Routes 
The application uses React Router for navigation between different pages. The routes are defined in the `App.tsx` file. 
routes :
- `/` - Renders the `blogs` component.
![alt text](./materials/AllBlogroute.png)
 - `/blog/create` - Renders the `CreateBlog` component for creating a new blog post.
 - `/blogs/:id` - Renders the `SingleBlog` component for displaying a single blog post based on the ID from the URL.
 - `/sign-in` - Renders the `CompleteSignin` component for user sign-in and registration.

