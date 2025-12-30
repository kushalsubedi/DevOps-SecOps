### ✅ **Task**

You need to create a GitHub Actions pipeline that meets the following requirements:

#### Create github actions pipeline to build and push docker images into dockerhub for your fellowship project that you have been doing.
  * Enforce proper tagging for both dev and production builds.
    
1. **Build and Push Docker Images**

   * Set up workflows to **build and push Docker images to DockerHub** automatically.
   * Use **GitHub Environments** to store environment-specific secrets and variables securely.

2. **Branch Strategy**
   
   * Maintain **two main branches**:

     * `dev`: for development and integration testing
     * `main`: for production-ready code
   * Ensure there are **two separate build workflows**, one for `dev` and one for `main`.

3. **Pull Request Checks**

   * When you create a **pull request from any `feature/*` branch into `dev`**, the workflow should:

     * Run any  checks you think are relevant (e.g., research)
     * Enforce **Conventional Commit Messages**

4. **Tagging Strategy**

   * Implement a **clear tagging strategy** for Docker images:

     * Development builds should be tagged in a way that identifies the branch and commit.
     * Production builds should use **semantic versioning**.
   

5. **Documentation**

   * Write clear documentation in your repository that:

     * Document the entire process. The more detail the better.
       

