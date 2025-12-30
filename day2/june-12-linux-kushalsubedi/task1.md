### Befor attaching new disk 
this image shows the current disk configuration of the system before attaching a new disk.
```bash
lsblk
```
![alt text](./materials/initial-lsblk.png)

### After attaching new disk 
This image shows the disk configuration after attaching a new disk.
```bash
lsblk
```
![alt text](./materials/image.png)



## format the partation
Format the disk partation using following command to xfs file system.
```bash
sudo mkfs.xfs /dev/sdc1
```

![alt text](./materials/formatpartation.png)

## New mounted disk 
Mount the newly formatted disk to a directory, for example, `/mnt/hdd`.
```bash
sudo mount /dev/sdc1 /mnt/hdd
```
![alt text](./materials/New-mounteddisk.png)

## Previous Var volume 
This image shows the previous `/var` volume before mounting the new disk.
```bash
df -h /var
```
![alt text](./materials/previous-var.png)


## After mounting it to /var
This image shows the `/var` volume after mounting the new disk.
```bash
df -h /var
```
![alt text](./materials/New-var.png)

## Add UUID in fstab
To ensure the new disk is mounted automatically at boot, add its UUID to the `/etc/fstab` file. First, get the UUID of the new disk using the following command:
```bash
blkid /dev/sdc1
```
Then, edit the `/etc/fstab` file and add the following line:
```
UUID=<your-uuid> /var xfs defaults 0 0
```
get UUID using command 
```bash
blkid /dev/sdb1
```

![alt text](./materials/image-1.png)

## After Booting 
After rebooting the system, verify that the new disk is mounted correctly by checking the `/var` directory:
```bash
df -h /var
```
![alt text](./materials/image-2.png)

## [Task 2](./task2.md)
