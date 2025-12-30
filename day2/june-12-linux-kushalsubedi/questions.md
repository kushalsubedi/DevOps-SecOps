Task 1
Create VM 
- Mount separate var partition(existing /var files should retain) with XFS filesystem after installation & mount it automatically on boot


Task 2
Create a user with its home directory & restricted bash shell
- Block “pwd” command as well


Task 3
- Write a script named /usr/local/bin/log-uptime.sh that appends the current system uptime to a file located at /var/log/uptime.log.
- Create a systemd service unit file named log-uptime.service which runs after target: network.target
- Log “service starting at <timestamp>” to /var/log/uptime.log before the script starts
- Create a systemd timer unit named log-uptime.timer that runs the service 2 minutes after boot & every 5 minutes
