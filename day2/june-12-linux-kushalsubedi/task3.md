## Task 3: 
- Write a script named /usr/local/bin/log-uptime.sh that appends the current system uptime to a file located at /var/log/uptime.log.
- Create a systemd service unit file named log-uptime.service which runs after target: network.target
- Log “service starting at <timestamp>” to /var/log/uptime.log before the script starts
- Create a systemd timer unit named log-uptime.timer that runs the service 2 minutes after boot & every 5 minutes
--- 
## Step 1: Create the Script
#### create user script file `/usr/local/bin/record-uptime.sh` 
![add script file](./materials/create-script.png)

## step2: Write the Script
![alt text](./materials/script.png)



## step3: Make your script executable 
![alt text](./materials/executable.png)
```bash
sudo chmod +x /usr/local/bin/record-uptime.sh
```
## step4 : Create the Systemd Service Unit File in location `/etc/systemd/system/log-uptime.service` 
![alt text](./materials/unit-systemd.png)
- <B>Description</b>: A brief description of the service.
- <b>After</b>: Specifies that the service should start after basic network is available .
- <b>Type</b>: Specifies that the service is a simple service that runs continuously.
- <b>Oneshot</b>: Specifies that the service should run only once when triggered.
- <b>ExecStart</b>: Specifies the command to execute when the service starts. (must be absolute path)

## step5: Create the Systemd Timer Unit File 
![alt text](./materials/timerfile.png)
- <b>Description</b>: A brief description of the timer.
- <b>OnBootSec</b>: Specifies that the timer should start 2 minutes after boot.
- <b>OnUnitActiveSec</b>: Specifies that the timer should trigger the service every 5 minutes.
- <b>Unit</b>: Specifies the service unit that this timer will trigger. (which is the service we created in step4)

- <b> Persistant</b>: Ensures that the timer continues to run even after a reboot.

## step6: Enable and Start the Timer
![alt text](./materials/enable-service.png)

## step7: Check the Status from Log file
![alt text](./materials/check-logs.png)

## step 8 : Check the Status of the Timer

![alt text](./materials/display-timer.png)

## step 9: Logs after some time 
![alt text](./materials/logs.png)
#### we can see that the uptime is logged every 5 minutes as specified in the timer unit file.




