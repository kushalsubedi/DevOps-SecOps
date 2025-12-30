
## Github Actions CI/CD Pipeline
Github action pipeline allows us to automate the process of building, testing, and deploying our applications. In this case, we will create a pipeline that builds and pushes Docker images to DockerHub for our fellowship project. 
--- 
## Class Work Task 
**Create two branches: main and test This workflow should only be triggered when you push your code to the test branch**

In this task i have created 2 workflow files 1 for the `main` branch and another for the `dev` branch. The `main` branch workflow is triggered on push events to the `main` branch, and the `dev` branch workflow is triggered on push events to the `dev` branch.
![alt text](./materials/mainpr.png)
![alt text](./materials/dev.png)
sincei have 2 pipelines the merge conflict resolution can be done solely in `dev` branch if it have any merge conflicts. and then we can create a pull request to the main branch 
## Git brabching strategy 
Github branching strategy is a way to manage the development process. We have created a branching strategy that includes two main branches: `dev` and `main`. The `dev` branch is used for development, each developer will create a feature branch from the `dev` branch, and after completing the feature the feature branch will be merged into the `dev` branch. The `main` is used for production-ready code. 
I have used a reference of git flow branching strategy to create this branching strategy. [Reference](https://www.atlassian.com/git/tutorials/comparing/git-flow-branching-strategy)

![alt text](./materials/git-flow.png)

## Q1 Steps to Create the Pipeline
1. **Create a GitHub Repository**: Start by creating a new repository on GitHub for your fellowship project.
![alt text](./materials/repo.png)
2. **Set Up DockerHub**: Create a DockerHub account and add a repository for your project.
3. **Create GitHub Actions Workflow**: In your repository, create a `.github/workflows` directory and add a YAML file for your workflow, e.g., `ci.yaml`.
4. **Define the Workflow**: In the YAML file, define the workflow to build and push Docker images. Below is an example of how the workflow might look:

```yaml
name: CI/CD - Docker Build & Push

on:
  push:
    branches:
      - main
      - dev
  pull_request:
    branches:
      - dev

jobs:
  test-and-validate:
    runs-on: ubuntu-latest
    steps:
      - name: Checkout code
        uses: actions/checkout@v4
        with:
            fetch-depth: 0  # Fetch all history for commit validation

      - name: Setup Node.js
        uses: actions/setup-node@v4
        with:
          node-version: '18'

      - name: Install dependencies
        run: yarn install --frozen-lockfile

      - name: Run node application tests
        run: echo "test pass for now .... "
    
    - name: Validate Conventional Commit Messages
        run: |
          set -e
          BASE_BRANCH="${{ github.base_ref || 'main' }}"
          echo "Comparing commits from origin/$BASE_BRANCH to HEAD..."

          CONVENTIONAL_REGEX="^(feat|fix|chore|docs|style|refactor|perf|test|build|ci|revert)(\\([a-z0-9-]+\\))?: .+"

          COMMITS=$(git log origin/$BASE_BRANCH..HEAD --pretty=format:"%s")
          echo "$COMMITS" | while IFS= read -r COMMIT; do
            # Skip merge commits
            if [[ "$COMMIT" =~ ^Merge\ [a-f0-9]{7,}\ into\ [a-f0-9]{7,}$ ]]; then
              echo "Skip merge commit: \"$COMMIT\""
              continue
            fi

            if [[ ! "$COMMIT" =~ $CONVENTIONAL_REGEX ]]; then
              echo "::error - Non-conforming commit: \"$COMMIT\""
              exit 1
            else
              echo "$COMMIT"
            fi
          done

          echo "All commit messages follow Conventional Commits."
        

  docker-build-and-push:
    needs: test-and-validate
    if: github.event_name == 'push'
    runs-on: ubuntu-latest
    steps:
      - name: Checkout code
        uses: actions/checkout@v4

      - name: Set up Docker Buildx
        uses: docker/setup-buildx-action@v3

      - name: Log in to DockerHub
        uses: docker/login-action@v3
        with:
          username: ${{ secrets.DOCKER_HUB_USERNAME }}
          password: ${{ secrets.DOCKER_HUB_PAT }}

      - name: Get short SHA
        id: vars
        run: echo "sha3=$(echo $GITHUB_SHA | cut -c1-3)" >> $GITHUB_OUTPUT

      - name: Set environment name
        id: envname
        run: |
          if [[ "${GITHUB_REF}" == "refs/heads/main" ]]; then
            echo "env=production" >> $GITHUB_OUTPUT
          else
            echo "env=development" >> $GITHUB_OUTPUT
          fi

      - name: Applying Docker tags
        id: tags
        run: |
          if [[ "${GITHUB_REF}" == "refs/heads/main" ]]; then
            echo "tag=prodv${{ steps.vars.outputs.sha3 }}" >> $GITHUB_OUTPUT
          else
            echo "tag=dev${{ steps.vars.outputs.sha3 }}" >> $GITHUB_OUTPUT
          fi

      - name: Print Environment
        run: echo "Using environment $ENVIRONMENT"
        env:
          ENVIRONMENT: ${{ steps.envname.outputs.env }}

      - name: Build and push Docker image
        uses: docker/build-push-action@v5
        with:
          context: .
          push: true
          tags: ${{ secrets.DOCKER_HUB_USERNAME }}/backend2:${{ steps.tags.outputs.tag }}


```
```mermaid
flowchart TD
    A[Push to main/dev branch/pr to dev ] --> B[Test and Validate Job]
    B --> C{Is it a push event?}
    C -- Yes --> D[Docker Build and Push Job]
    C -- No --> E[Skip Docker Build and run test Job]
 
```
I have followed the above strategy because we often run test-and-validate state in every PR and push, so i didn't add any conditions to for test and verify step but i add a condition to docker build and push job. 


## Above pipeline is used to build and push docker image to Dockerhub for the backend project

**Steps mentioned in the pipeline:**
- The pipeline is triggered on push events to the `main` and `dev` branches,
  and on pull requests to the `dev` branch.
- The `test-and-validate` job checks out the code, sets up Node.js,
  installs dependencies, runs tests, and checks for conventional commit messages.
For conventional commit checks i have used the `webiny/action-conventional-commits` action. [Reference](https://github.com/webiny/action-conventional-commits)


   - The `Conventional Comit test` kept failing due to ,y previous merge conflict resolution commit and the merge hash so i had to use the bash script to skip the merge commits and check only the commit messages.

```bash 
    - name: Validate Conventional Commit Messages
        run: |
          set -e
          BASE_BRANCH="${{ github.base_ref || 'main' }}"
          echo "Comparing commits from origin/$BASE_BRANCH to HEAD..."

          CONVENTIONAL_REGEX="^(feat|fix|chore|docs|style|refactor|perf|test|build|ci|revert)(\\([a-z0-9-]+\\))?: .+"
            # use regex pattern to match conventional commit messages
          COMMITS=$(git log origin/$BASE_BRANCH..HEAD --pretty=format:"%s")
          echo "$COMMITS" | while IFS= read -r COMMIT; do
            # Skip merge commits because they often contain merge hashes
            # and do not follow conventional commit format.
            if [[ "$COMMIT" =~ ^Merge\ [a-f0-9]{7,}\ into\ [a-f0-9]{7,}$ ]]; then
              echo "Skipping merge commit: \"$COMMIT\""
              continue
            fi
        
            # Check if the commit message matches the conventional commit regex
            # If it does not match, print an error message and exit with a non-zero status
            # If it matches, print a success message
            if [[ ! "$COMMIT" =~ $CONVENTIONAL_REGEX ]]; then
              echo "::error ::Non-conforming commit: \"$COMMIT\""
              exit 1
            else
              echo "$COMMIT"
            fi
          done

          echo "All commit messages follow Conventional Commits."
```
## Failing the pipeline with invalid commit message
![alt text](./materials/commit.png)
- We can look at our pipeline logs and see that the `test-and-validate` job has failed due to an invalid commit message.![alt text](./materials/badcomit.png)
![alt text](./materials/failedsummary.png)

## passing the pipeline with valid commit message
![alt text](./materials/passingcommit.png)

## The Build process
- The `docker-build-and-push` job runs after the `test-and-validate` job,
  but only if the event is a push (not a pull request). Because we might not want to build the docker image on every pull requests. this also helps to prevent unnecessary builds and pushes to DockerHub when working on feature branches.
![alt text](./materials/only-on-push.png)

- The build and push job checks out the code, sets up Docker Buildx, logs in to DockerHub using secrets stored in GitHub, In this case i have stored my secrets in Github action secrets.
![alt text](./materials/secrets.png) 
  - To add your secrets go to your repository settings then click on `Secrets and variables` and then `Actions`. and add your secrets there.

- The get short SHA step extracts the first three characters of the commit SHA and sets it as output variable `sha3`. This will be used for tagging the Docker image. to make unique tags
![alt text](./materials/Print.png)
In this case it is printing 4 characters because their might be a commit with the same first 3 characters.

- The set environment name step determines whether the build is for production or development based on the branch name.This prints out the environment name as `production` for the `main` branch and `development` for the `dev` branch.
- The applying Docker tags step sets the Docker image tag based on the branch name. For production builds, it uses the format `prodv<short_sha>`, and for development builds, it uses `dev<short_sha>`.
- The build and push step builds the Docker image and pushes it to DockerHub 
---

## Running pipeline in PR from feature to dev branch
**steps** 
1. Create a dev branch from main branch
2. Create a `feature` branch from dev branch, with naming convention `feature/<feature-name>`
3. Make changes in the `feature` branch and commit them.
4. Push the `feature` branch to the remote repository.
5. Create a pull request from the feature branch to the `dev` branch.

After creating the pull request you will see that the pipeline has triggered and the `test-and-validate` job is running. This job will run the test cases and check for conventional commit messages. If the tests pass and the commit messages are valid, the pull request can be merged into the `dev` branch.
![alt text](/materials/1.png)
Skipping the Build process in PR 
![alt text](/materials/2.png)
![alt text](./materials/3.png)

Since our test-and-validate job has passed, we can merge the pull request into the `dev` branch. Adter merging the pull request, the `docker-build-and-push` job will be triggered automatically. This job will build and push the Docker image to DockerHub with the appropriate tag based on the branch name. 
Running Build process after merge and on succes of job 1
![alt text](./materials/4.png)
- Check your Docker Hub repository to see the newly pushed image with the tag `dev<short_sha>`.
![alt text](./materials/5.png)
---
## pushing into main branch 
To push the changes into the `main` branch, follow these steps:
1. Create a pull request from the `dev` branch to the `main` branch.
2. After the pull request is created, the `test-and-validate` job will run again to ensure that the code is still valid.
3. If the tests pass, the pull request can be merged into the `main` branch
4. After merging the pull request, the `docker-build-and-push` job will be triggered automatically.
![alt text](./materials/dev-to-main.png)
**Running Pipeline** 
![alt text](./materials/dev-to-main-running.png)
**Both jobs are passed**
![alt text](./materials/passed.png)
- Now you can check your Docker Hub repository to see the newly pushed image with the tag `prodv<short_sha>`.
![alt text](./materials/imageindockerhub.png)

## using Semantic versioning for production builds

semantic versioning is a pattern for versioning projects that uses three major components: major, minor, and patch. The format is `MAJOR.MINOR.PATCH`.
- In the above pipeline, we can use semantic versioning for production builds by modifying the `applying Docker tags` step. 
![alt text](./materials/semvar.png)
![alt text](./materials/sem-var.png)
--- 

## Frontend pipeline
- The frontend pipeline is similar to the backend pipeline, but it uses React instead of Node.js

[Reference to Frontend pipeline ](./code/fe.yaml)

## Github repo 
[Backend](https://github.com/kushalsubedi/backend2)<br>
[Frontend](https://github.com/kushalsubedi/frontend)
