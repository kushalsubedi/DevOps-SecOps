## Q1. Self Hosted Runners
To configure self-hosted runners for both backend and frontend applications, you need to set  your VM with the guide provided by github runner. 
![alt text](./materials/runnersetup.png) 
after setting up the steps you will find your runners listed im the actions 
![alt text](./materials/runners.png)


## Q2. Selective Workflow Triggers
When There are more than one projects in a repository and you want to trigger workflows based upon changes in specific directories, you can use the `path` option on the `on` key in your workflow file. This allows you to specify which directories or files should trigger the workflow.
![alt text](./materials/2.1.png)
You can see i have 3 directories in my repository, backend1, backend2 and frontend. 
![alt text](./materials/2.2.png) 
In the above image i have specify path for the workflow, the workflow will obly trigger when there are changes in the backend1 directory.
example of the workflow file is as follows:
```yml
name: CI and CD for Frontend Code
on:
  push:
    paths:
      - 'frontend/**'
    branches:
      - dev
      - main
  pull_request:
    paths:
      - 'frontend/**'
    branches:
      - dev
permissions:
```
To not trigger the workflow on changes to non-code files, you can simply not include those files in the `paths` section. For example, if you want to ignore changes to `README.md`,
```yml
name: CI and CD for Frontend Code
on:
  push:
    paths:
      - 'frontend/**'
```
remove readme from frontend directory and place it in the root directory of the repository. This way, changes to `README.md` will not trigger the workflow.

The selective workflow trigger with different workflows files have created diffrent actions for the frontend and backend applications.
![alt text](./materials/selective-workflow1.png)
![alt text](./materials/selective-workflow2.png)
![alt text](./materials/selective-workflow3.png)

---
## Q3. Building both backend and frontend applications using caching 
To build both backend and frontend applications using caching in GitHub Actions, you can use the `actions/cache` action to cache dependencies and build outputs. This will speed up your builds by reusing previously cached data.
![alt text](./materials/2.3.png)
In this example i have used caching for frontend application where i have implemented caching for node modules, this will cache the dependencies and they will be reused in subsequent builds, speeding up the process. 
![alt text](./materials/2.4.png)
You can see all caches in the action tab under the "Caches" section. Each cache is identified by a unique key, and you can see when it was last used.

**Caching comes with some limitations:**
- Caches are not shared betI haveen different branches.
- sometime caches can become stale if dependencies change, so you may need to update the cache key.
- Caches uses disk space, so it will be limited by the storage available in your GitHub Actions environment.

**Uploading build images to docker hub implmenting tagging:**
First of i i have set up a  workflow job to create semantic versioning tags for the build images.
![alt text](./materials/semantic-release.png)
```yml
  create_semantic_version:
    needs: test_and_gh_page_deployment
    if: github.event_name == 'push' || github.event_name=='workflow_dispatch'
    runs-on: [self-hosted]
    steps:
      - name: checkout code
        uses: actions/checkout@v4
        with:
          fetch-depth: 0

      - name: setup-node
        uses: actions/setup-node@v4
        with:
          node-version: 22
      - name: Install Yarn
        run: |
            npm -i g yarn
      - name: Semantic release
        env:
          GITHUB_TOKEN: ${{secrets.GH_PAT}}
        run: npx semantic-release
```
This will create a tag using npm tool semantic release, which will automatically generate a version number based on the commit history and push it to the repository.

**Building Docker image with Tagging:**
```yml
  build_and_push_docker_image:
    needs: create_semantic_version
    if: github.event_name == 'push' || github.event_name == 'workflow_dispatch'
    runs-on: [self-hosted]

    steps:
      - name: Checkout code
        uses: actions/checkout@v4
        with:
          fetch-depth: 0

      - name: Log in to DockerHub
        uses: docker/login-action@v3
        with:
          username: ${{ secrets.DOCKER_HUB_USERNAME }}
          password: ${{ secrets.DOCKER_HUB_PAT }}

      - name: Set up Docker Buildx
        uses: docker/setup-buildx-action@v3

      - name: Get latest version from tag
        id: version
        run: |
          VERSION=$(git describe --tags --abbrev=0)
          VERSION_NUMBER=${VERSION#v}
          echo "version=$VERSION_NUMBER" >> "$GITHUB_OUTPUT"

      - name: List frontend files
        run: ls -R ./frontend

      - name: Build Docker image (locally before push)
        run: |
          docker build -t ${{ secrets.DOCKER_HUB_USERNAME }}/frontend-app:v${{ steps.version.outputs.version }} -f ./frontend/Dockerfile ./frontend

      # Trivy scan report
      - name: Download Trivy HTML template
        run: |
          curl -sSL https://raw.githubusercontent.com/aquasecurity/trivy/main/contrib/html.tpl -o trivy-template.tpl

      - name: Set up Trivy
        uses: aquasecurity/setup-trivy@v0.2.0
        with:
          version: v0.64.1

      - name: Run Trivy scan and generate HTML
        run: |
          trivy image ${{ secrets.DOCKER_HUB_USERNAME }}/frontend-app:v${{ steps.version.outputs.version }} \
            --format template \
            --template "@trivy-template.tpl" \
            -o scan-frontend.html

      - name: Push Trivy report to GitHub Pages (main only)
        if: github.ref == 'refs/heads/main'
        run: |
          git config --global user.email "ci-bot@github.com"
          git config --global user.name "CI Bot"
          mkdir gh-pages-repo
          git clone https://x-access-token:${{ secrets.GH_PAT }}@github.com/${{ env.PAGES_REPO }} gh-pages-repo
          mkdir -p gh-pages-repo/scan/frontend
          cp scan-frontend.html gh-pages-repo/scan/frontend/scan-frontend.html

          cd gh-pages-repo
          git add .
          git commit -m "chore(report): update Trivy scan report for v${{ steps.version.outputs.version }}" || echo "No changes to commit"
          git push origin main

      # Push Docker image to DockerHub
      - name: Push Docker image on main branch (version + latest)
        if: github.ref == 'refs/heads/main'
        uses: docker/build-push-action@v5
        with:
          context: ./frontend
          file: ./frontend/Dockerfile
          push: true
          tags: |
            ${{ secrets.DOCKER_HUB_USERNAME }}/frontend-app:v${{ steps.version.outputs.version }}
            ${{ secrets.DOCKER_HUB_USERNAME }}/frontend-app:latest
          cache-from: type=local,src=/tmp/.buildx-cache
          cache-to: type=local,dest=/tmp/.buildx-cache-new

      - name: Push Docker image on dev branch (version only)
        if: github.ref == 'refs/heads/dev'
        uses: docker/build-push-action@v5
        with:
          context: ./frontend
          file: ./frontend/Dockerfile
          push: true
          tags: ${{ secrets.DOCKER_HUB_USERNAME }}/frontend-app:v${{ steps.version.outputs.version }}
          cache-from: type=local,src=/tmp/.buildx-cache
          cache-to: type=local,dest=/tmp/.buildx-cache-new

      - name: Move updated Docker cache
        run: |
          rm -rf /tmp/.buildx-cache
          mv /tmp/.buildx-cache-new /tmp/.buildx-cache

      - name: Save Docker image to tar file (main only)
        if: github.ref == 'refs/heads/main'
        run: |
          docker save ${{ secrets.DOCKER_HUB_USERNAME }}/frontend-app:v${{ steps.version.outputs.version }} -o frontend-app-v${{ steps.version.outputs.version }}.tar

      - name: Upload image to GitHub Release (main only)
        if: github.ref == 'refs/heads/main'
        env:
          GH_TOKEN: ${{ secrets.GH_PAT }}
        run: |
          VERSION="v${{ steps.version.outputs.version }}"
          FILE="frontend-app-${VERSION}.tar"
          gh release upload "$VERSION" "$FILE" --repo ${{ github.repository }} --clobber
                                              
``` 
In this workflow job I have first log in to DockerHub using the `docker/login-action`. Then I have set up Docker Buildx, which is a Docker CLI plugin for extended build capabilities with BuildKit.
I have then get the latest version from the tag using `git describe --tags --abbrev=0`, which gives us the latest tag in the format `v_._._`. I have then build the Docker image using the `docker build` command, tagging it with the version number I have obtained earlier.
I then run a Trivy scan on the Docker image and generate an HTML report. The report is then pushed to GitHub Pages under the `/scan/frontend` directory.
Finally, I have push the Docker image to DockerHub with two tags: one with the version number and another with the `latest` tag. If the branch is `main`, I have also save the Docker image to a tar file and upload it to the GitHub Release.
**Checking the Docker image in DockerHub:**
![alt text](./materials/tag-images.png)
I have can see the images are tagged with the version number and latest tag, this will help us to identify the latest build image.

Similar Tags I havere created for the backend application as I havell, you can refer to the backend workflow file for more details. 

To deploy the application on seperate vm, i have ssh into the vm and ran the docker compose command to start the application.
![alt text](./materials/deploy.png)


## Q4. Deploying Frontend to GitHub Pages
To deploy the frontend application to GitHub Pages, I have upload the dist generated by the build process to the `kushalsubedi.github.io` repository.
using the pipeline. 

For the process i have used the following job 
```yml

jobs:
  test_and_gh_page_deployment:
    runs-on: [self-hosted]
    steps:
      - name: Checkout Code
        uses: actions/checkout@v4
        with:
          fetch-depth: 0
      #Check Conventional Commits

      - name: Validate commit message
        run: chmod +x .github/scripts/check_commit.sh && .github/scripts/check_commit.sh
      # Install dependencies and cache it
      - name: setup-node
        uses: actions/setup-node@v4
        with:
          node-version: '22.0.0'
      - name: Install Yarn
        run : |
          npm i -g yarn
      - name: Install deps
        run : |
          cd frontend
          yarn install --frozen-lockfile
          yarn add vite@5.2.10
        env:
          NODE_ENV: development

      - name: Build frontend dist
        run: |
          cd frontend
          yarn build
        env:
          VITE_CLERK_PUBLISHABLE_KEY: ${{secrets.VITE_CLERK_PUBLISHABLE_KEY}}

      - name: Checkout GitHub Pages repo
        uses: actions/checkout@v4
        with:
          repository: ${{ env.PAGES_REPO }}
          token: ${{ env.PAGES_TOKEN }}
          path: pages-repo
          ref: main
      - name: Transfer code to gh page
        run: |
          cp -r frontend/dist/. pages-repo/
        shell: bash

      - name: Commit to gh page
        run: |
          cd pages-repo
          git config user.name "GitHub Actions Bot"
          git config user.email "actions@github.com"

          if git diff --quiet && git diff --cached --quiet; then
            echo "No changes to commit."
          else
            git add .
            git commit -m "Deploy frontend build"
            git push origin main
          fi
        shell: bash
```

![alt text](./materials/gh-page-job.png)
after the job is completed I have can see the frontend application is deployed to the `kushalsubedi.github.io` repository.
![alt text](./materials/gh-page.png)

In the repository I have can see a push request is being created by github bot to update the changes in the `main` branch of the `kushalsubedi.github.io` repository.
![alt text](./materials/bot.png)

## Deploying Backend to another virtual machine
To deploy the backend application to another virtual machine, I have used the `ssh` action.
![alt text](./materials/deploy-backend.png)
```yml
  deploy_docker:
    needs: build_and_push_docker_image
    runs-on: self-hosted
    if: github.event_name == 'push' || github.event_name == 'workflow_dispatch'
    steps:
      - name: Deploy via SSH
        run: |
          echo "${{ secrets.SSH_KEY }}" > sshkey
          chmod 600 sshkey

          mkdir -p ~/.ssh
          ssh-keyscan -H ${{ secrets.SSH_HOST }} >> ~/.ssh/known_hosts

          ssh -o StrictHostKeyChecking=no -i sshkey ${{ secrets.SSH_USER }}@${{ secrets.SSH_HOST }} \
          "cd ~/dockerdeploy &&  docker compose up -d"
```


To perform the action I have followed following steps:
- Created public and private SSH keys for the self-hosted runner.
![alt text](./materials/authorized-key.png)
- added the public key to the `~/.ssh/authorized_keys` file on the target virtual machine.
- added the private key to the GitHub Secrets as `SSH_KEY`.
- on workflow stored the private key content as a file to use it with `ssh -i `
- use `ssh -o StrictHostKeyChecking=no -i sshkey ${{ secrets.SSH_USER }}@${{ secrets.SSH_HOST }} \` 
I have used this command to connect to the target virtual machine and run the `docker compose up -d` command to start the backend application.
- The docker compose i have used is as follows:
![alt text](./materials/succes-job.png)
The pipeline is linear and the backend application is deployed to the target virtual machine using the `docker compose` command.
- Also followed the same steps for backend2 application.
**Deployed application in the host machine**
![alt text](./materials/docker-ps.png)
we can see that after the succesful pipeline the applications are deployed and are running in the target virtual machine.

## For workflow i have used following approach.
- I ran all other jobs in github runner and only use self hosted runner for the deployment job, this is because the self-hosted runner is slow and it takes a lot of time to complete the job. and lots of job kept failing due to timeout.
```yml

services:
  db:
    image: postgres:16
    container_name: db
    environment:
      POSTGRES_DB: fellowship
      POSTGRES_USER: fellowship
      POSTGRES_PASSWORD: 11
    ports:
      - "5455:5432"
    volumes:
      - db_data:/var/lib/postgresql/data
    networks:
      - backend-network
    restart: always

  backend:
    image: kushalsubedi/backend1:latest
    container_name: backend
    ports:
      - "3000:3000"
    networks:
      - backend-network

  backend2:
    image: kushalsubedi/backend2:latest
    container_name: backend2
    ports:
      - "3001:3001"

    networks:
      - backend-network


volumes:
  db_data:

networks:
  backend-network:
    driver: bridge


```
## 4. Security Scanning
I have have integrated a Trivy security scan for our Docker images. The scan results are generated in an HTML report format and published to GitHub Pages under the `/scan` directory.
![alt text](./materials/trivy-scan-p.png)
the Yaml code for setting up trivy looks like following 
```yml
      # Trivy scan report
      - name: Download Trivy HTML template
        run: |
          curl -sSL https://raw.githubusercontent.com/aquasecurity/trivy/main/contrib/html.tpl -o trivy-template.tpl

      - name: Set up Trivy
        uses: aquasecurity/setup-trivy@v0.2.0
        with:
          version: v0.64.1

      - name: Run Trivy scan and generate HTML
        run: |
          trivy image ${{ secrets.DOCKER_HUB_USERNAME }}/frontend-app:v${{ steps.version.outputs.version }} \
            --format template \
            --template "@trivy-template.tpl" \
            -o scan-frontend.html

      - name: Push Trivy report to GitHub Pages (main only)
        if: github.ref == 'refs/heads/main'
        run: |
          git config --global user.email "ci-bot@github.com"
          git config --global user.name "CI Bot"
          mkdir gh-pages-repo
          git clone https://x-access-token:${{ secrets.GH_PAT }}@github.com/${{ env.PAGES_REPO }} gh-pages-repo
          mkdir -p gh-pages-repo/scan/frontend
          cp scan-frontend.html gh-pages-repo/scan/frontend/scan-frontend.html

          cd gh-pages-repo
          git add .
          git commit -m "chore(report): update Trivy scan report for v${{ steps.version.outputs.version }}" || echo "No changes to commit"
          git push origin main

      # Push Docker image to DockerHub
      - name: Push Docker image on main branch (version + latest)
        if: github.ref == 'refs/heads/main'
        uses: docker/build-push-action@v5
        with:
          context: ./frontend
          file: ./frontend/Dockerfile
          push: true
          tags: |
            ${{ secrets.DOCKER_HUB_USERNAME }}/frontend-app:v${{ steps.version.outputs.version }}
            ${{ secrets.DOCKER_HUB_USERNAME }}/frontend-app:latest
          cache-from: type=local,src=/tmp/.buildx-cache
          cache-to: type=local,dest=/tmp/.buildx-cache-new
```
In the process I have dif following steps:
1. **Download Trivy HTML Template**: I have download the Trivy HTML template to format
2 **Set up Trivy**: I have set up Trivy using the `aquasecurity/setup-trivy` action.
3. **Run Trivy Scan**: I have run the Trivy scan on the Docker image and generate an HTML report.
4. **Push Trivy Report to GitHub Pages**: I have push the Trivy report to GitHub Pages under the `/scan/frontend` directory, for backend it is `/scan/backend`.
5. **Push Docker Image to DockerHub**: I have push the Docker image to DockerHub with the version and latest tags.
1. **Save Docker Image to Tar File**: I have save the Docker image to a tar file and upload it to the GitHub Release.
![alt text](./materials/frontend-trivy.png)
Bacend1 Trivy scan is similar to the frontend, you can refer to the backend workflow file for more details.
![alt text](./materials/backend-trivy.png)
Backend2 Trivy scan is similar to the frontend, you can refer to the backend workflow file for more details.
![alt text](./materials/backend2-trivy.png)
links 
## [Frontend Trivy Report](https://kushalsubedi.github.io/scan/frontend/scan-frontend.html)
## [Backend1 Trivy Report](https://kushalsubedi.github.io/scan/backend/scan-backend.html)
## [Backend2 Trivy Report](https://kushalsubedi.github.io/scan/backend2/scan-backend.html)

## Q5. More Task
In addition to the regular build artifacts, I have have produced Docker image exports of both the frontend and backend applications. These exports are published as downloadable artifacts in the GitHub Actions workflow.
In workflow i have used `github release upload` to upload the Docker image tar files as artifacts.
```yml
      - name: Save Docker image to tar file (main only)
        if: github.ref == 'refs/heads/main'
        run: |
          docker save ${{ secrets.DOCKER_HUB_USERNAME }}/frontend-app:v${{ steps.version.outputs.version }} -o frontend-app-v${{ steps.version.outputs.version }}.tar

      - name: Upload image to GitHub Release (main only)
        if: github.ref == 'refs/heads/main'
        env:
          GH_TOKEN: ${{ secrets.GH_PAT }}
        run: |
          VERSION="v${{ steps.version.outputs.version }}"
          FILE="frontend-app-${VERSION}.tar"
          gh release upload "$VERSION" "$FILE" --repo ${{ github.repository }} --clobber
```
![alt text](./materials/release-code.png)
![alt text](./materials/release-page.png)
In this release there was change on backend application only so the release page doesn't contain frontend artifacts, but you can see the backend artifacts are uploaded as I havell.
![alt text](./materials/fe-release.png)
In this release I have can see frontend was included and backend2 was not included, this is because the backend2 was not changed in the commit that triggered the release.
## [RELEASE-LINK](https://github.com/kushalsubedi/code/releases)

for the release i have folloI haved the following steps
1. feature branch is pushed to the dev branch, the dev branch will create bete release or pre-release. this is not the actual release but it will create a tag based upon the commit message with dev tag, which can be useful for developers to test the changes before merging to main branch.
![alt text](./materials/dev-release.png)
2. when the code is merged to the main branch, it will create a release based upon the commit message with the version number, this will be the actual release. 
![alt text](./materials/puresem.png)
this will create pure semantic release, which will create a tag based upon the commit message and push it to the repository.

## Pipeline flow 
push to dev branch/pr to dev -> check the commit message
Merge to dev/ push to dev -> create beta release with dev tag using semantic versioning
Merge to main branch -> create release with version number using semantic versioning

```mermaid
graph TD;
    A[Push to dev branch] --> B[Check commit message];
    B --> C{Is commit message valid?};
    C -->|Yes| D[Merge to dev];
    C -->|No| E[Fail];
    D --> F[Create beta release with dev tag];
    F --> G[Push to main branch];
    G --> H[Create release with version number];
```
![alt text](./materials/pipeline.png)
I have followed linear pipeline flow, and break down the frontend and backend applications pipeline so that it will be easier to manage and debug.

## CODES

## Workflow [CODE](./code/)

## Challenges I have faced
- Due to self-hosted runners, the pipeline move very slowly and many times it was failing due to timeout. I have even waited 1 hour for a pipeline to complete.
![alt text](./materials/failed.png)
- I have faced issues with caching, sometimes the cache was not being used and the build was taking longer than expected. 
- While setting up trivy, I have faced issues with the HTML report generation, it was not generating the report as expected. I have to manually download the template and use it in the workflow.
- I have faced issues while creating the release, sometimes the release was not being created as expected.
- To upload artificat to GitHub Release, I have to use `gh release upload` command.
