
### **Requirements**

1. **Self-Hosted Runners**

   * Configure **two separate self-hosted runners**:

     * One dedicated to building the backend.
     * One dedicated to building the frontend.
   * Ensure each workflow uses the correct runner.

2. **Selective Workflow Triggers**

   * Workflows must **only trigger** when changes occur in their respective directories (`frontend/` or `backend/`).
   * Changes to non-code files (e.g., `README.md`) must **not trigger any builds**.

3. **Build and Deployment**

   * **Backend:**

     * Build the whole (backend and frontend) application implementing caching.
     * Upload the build artifacts to GitHub so they can be downloaded later.
     * Upload the images into dockerhub with proper tagging.
     * Deploy your application on a seprate VM and deploy the latest build images.
     * After code goes into the main branch create a github release based on the newest tagged version.

   * **Frontend:**

     * Build the frontend application and implement caching.
     * Deploy the built frontend site to **GitHub Pages** automatically. It should update everytime the frontend changes.

   * **Database

     * For your postgres database create a  database migration pipeline through Github Actions. It should be able to implement migrations and also rollback the migrations as well.(Manual triggers)


4. **Security Scanning**

   * Integrate a **Trivy security scan** for your application or Docker images.
   * Generate an **HTML report** of the scan results.
   * Publish the report in **GitHub Pages** under a separate path such as `/scan`.


Document should be well written.

5. **More Task**

   * In addition to the regular build artifacts:

     * Produce **Docker image exports** of both the frontend and backend applications.
     * Publish the exports as downloadable artifacts.
   * Update the deployed frontend site to include a **download button or link** that allows users to download these artifacts easily.





