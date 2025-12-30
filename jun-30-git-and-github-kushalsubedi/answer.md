## submission by Kushal Subedi

## Git and Github
- Git is a version control tool based upon unix, It is used to track changes in files and folder
- Github is a central repository where user can push their changes and also provides a collaborative environment for a team to work together

## Creating a Repository in git and using it
1. Run the following command in a folder where you want git to track your changes
```bash
git init .

```
2. use `git status` to view tracked and untracked changes in your working directory.

3. use `git add <filename>` to add specific file to git staging area or use `git add .`  to add all files in staging area. you can also use `.gitignore` file to filter files and folders that are not required to be stage
![alt text](./materials/tracked-untracked.png)

4. use `git commit -m "commit message"` to commit the changes in staging area to the local repository
5. use `git log` to view the commit history of the repository
![alt text](./materials/gitlog.png)

## Q1. Using git hooks in pre-commit inprevious code
- Git hooks are scripts that run automatically at certain points in the Git workflow. They can be used to enforce rules, run tests, or perform other actions before or after certain Git commands.
- To use git hooks in the pre-commit phase, you can create a script in the `.git/hooks/pre-commit` file. This script will run every time you try to commit changes.

![alt text](./materials/pre-commit.png)
**Setting it for my pyhton project:**
In this python project i want to ensure that formatting is proper, and it can build docker image succesfully before committing the changes. So I will create a pre-commit hook that checks for these conditions. Assitionally i have also added a commit-message check to ensure semantic commit messages.<br>
**Running pre-commit hook:**
![alt text](./materials/runningpre.png)
![alt text](./materials/precommitfail.png) <br>
**Creating pre-commit hook:** <br>
[precommit-build](./code/precommit-build.sh) <br>
[precommit-message-format](./code/python-precommit-msg.sh)

## Q2. You accidentally committed sensitive credentials to Git repository. How would you remove them from the entire history. (Simulate the process with solution)
- If you accidentally committed sensitive credentials to a Git repository, you can remove them from the entire history using the `git filter-repo` command or the `BFG Repo-Cleaner`. This will rewrite the commit history and remove the sensitive information from all commits.
- **Using git filter-repo:**
```bash
pip install git-filter-repo
```
- Then you can use the following command to remove the sensitive file from the entire history:
```bash
git filter-repo --path <file_path> --invert-paths 
```

add `--force` flag to force the changes

re attach original remote repository
```bash
git remote add origin <remote_repository_url>
```
add your changes to the remote repository
```bash
git push origin --force
```

**Convenction to follow:**
- use pre commit hooks to ensure that sensitive information is not committed to the repository in the first place.
- Use `.gitignore` file to ignore files that contain sensitive information.
- Use environment variables to store sensitive information instead of hardcoding them in the code.

![alt text](./materials/update-commit.png)
we can see that the commit has been deleted and a new commit has been created with the changes made in the previous commit. The sensitive information is no longer present in the commit history.

## Q3.  A developer has accidentally deleted the a local branch. can we recover it? How?
Yes it is very possible to recover a deleted branch in git. even if the branch is unmerged, git keeps a reference to the last commit of the branch in the reflog. You can use the following command to recover it:

```bash
git reflog
```
This command will show you a list of all the recent actions in your repository, including the commits made on the deleted branch. You can find the commit hash of the last commit on the deleted branch and then checkout that commit to recover the branch.
```bash
git checkout -b <branch_name> <commit_hash>
```
![alt text](./materials/reflog.png)

## Q4. Simulate the merge conflict and resolve it.
![alt text](./materials/branches.png)
To simulate a merge conflict, i have created `new_dev` branch from main , in the branch i will make changes to the same file that is aslo being modified in the `dev` branch. and try to merge them together.

```mermaid 
graph TD;
    A[main] --> B[new_dev];
    A --> C[dev];
    B --> D[conflict_file.txt];
    C --> D;
```
To resolve the merge conflict, i will follow these steps:
1. First, i will checkout to the `new_dev` branch and merge the `dev` branch into it.
```bash
git checkout new_dev
git merge dev
```
2. This will result in a merge conflict in the `answer.md` file.
3. I will open the `answer.md` file and resolve the conflict by choosing the changes i want to keep.
![alt text](./materials/conflict.png)
4. Open the conflict file in a text editor, and you will see the conflict markers `<<<<<<<`, `=======`, and `>>>>>>>`. or open it with a merge tool like `git mergetool` , `vs code merge editor` 
5. you will see `head`, `new_dev` and `dev` changes in the file, you can choose which changes to keep or modify them as needed.
 - head is the current branch you are on, in this case `new_dev`
 - `new_dev` is the branch you are merging into 
 - `dev` is the branch you are merging from 
 you can choose to keep changes from either branch or both, depending on your requirements. 
![](materials/merge-editor.png)
6. After resolving the conflict, i will save the file and add it to the staging area.
 ```bash
 git add answer.md
```

**Proper way of merging branches:** <br>

**rebase & merge**
- Rebase is a way to integrate changes from one branch into another by applying the changes on top of the other branch. This results in a linear history and makes it easier to understand the changes made in the repository.
```mermaid 
graph TD;
    A[main] --> B[new_dev];
    A --> C[dev];
    B --> D[conflict_file.txt];
    C --> D;
    D --no new commit hash--> E[merged_file.txt];
```
- Merge is a way to integrate changes from one branch into another by creating a new commit that combines the changes from both branches. This results in a non-linear history and can make it harder to understand the changes made in the repository.
```mermaid
graph TD;
    A[main] --> B[new_dev];
    A --> C[dev];
    B --> D[conflict_file.txt];
    C --> D;
    D --> F[new commit hash];
    F --> E[merged_file.txt];
```
- Rebase is used if their is no conflict between the branches, and you want to keep a linear history of the changes made in the repository.
- Merge is used if there are conflicts between the branches, or if you want to keep the history of the changes made in both branches.
![alt text](./materials/rebase.png)
![alt text](./materials/rebase-head.png)