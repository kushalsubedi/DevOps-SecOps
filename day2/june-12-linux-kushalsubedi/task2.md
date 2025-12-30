## Task : Create a user with its home directory & restricted bash shell, Block pwd command as well 

### Step 1: Create a User with Home Directory
```bash
sudo useradd -m -s /bin/rbash mynewtest
```
![alt text](./materials/usercreation.png)

### Step 2: Set Password for the User
```bash
sudo passwd mynewtest
```
### Step 3: Restrict the User's Shell
To restrict the user's shell, we will use `rbash` (restricted bash). This is already done in Step 1 by specifying `-s /bin/rbash`.

### Step 4: Block the `pwd` Command
To block the `pwd` command for the user
- symlink the all command command to `mynewtest/bin/` execpt `pwd`
![alt text](./materials/nopwd.png)

ensure that their is no `pwd`

### step 5: override PWD command in .bashrc of the user 
![alt text](./materials/override.png)

### step 6: Ensure 'pwd' command is blocked and it doesn't show the current directory
![alt text](image.png)

### step 7: also change the group of `.bashrc` to root only and doesn't allow user to change the file for security

# Method 2 
#### you can alias the `pwd` command to something else in the user's `.bashrc` file
```bash
echo "alias pwd='echo \"Command not allowed\"'" >> /home/mynewtest/.bashrc
```
#### to show that the command is blocked but with this approch user can bypass the alias by using `command pwd` or `\pwd` to get the current directory, so this method is not secure.




# Findings and Catches 
![alt text](./materials/catch.png)
#### _eventhough the the pwd command is blocked, and also have been overrided, but user can still use `command pwd` to get the current directory, even after changing the permission of `root` user `pwd` to `root` only, the user can still use `command pwd` to get the current directory, this is because the `command` is a built-in command in bash and it bypasses the restricted shell._ 

# Solution 
![alt text](./materials/enable-npwd.png)
TO completely block `pwd` from current shell you can use the command `enable -n pwd` which will disable the `pwd` command in the current shell session, and it will not be available for the user to use.

add this command to the user's `.bashrc` file to ensure that the `pwd` command is blocked in every session.


## [Task 3](./task3.md)