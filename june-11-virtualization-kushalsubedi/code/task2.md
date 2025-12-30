## Assignment 1 : _logical volume management_
### Date: 2025-06-11
### submitted by: Kushal subedi

---

## Task 2: _Extend root volume in fedora using logical volume mount_

### 1. Install Fedora in Virtual box 
![alt text](../materials/fedoraVM.png)

### 2. Display information about total space available in the system using command `df -h` 
![alt text](../materials/df-h.png)

### 3. Check if free block is available or not by using command `lsblk`
![lsblk](../materials/lablk-before.png)

### 4. Add new volume to your virtualized fedora
![alt text](../materials/addedvolume.png)

## _the new volume is added as external device sdb_

### 5. Create physical volume using command `pvcreate`
![alt text](../materials/pvcreate.png)

### 6. Extend and resize the volume group to fedora volume group 
## - use `vgextend fedora_vbox /dev/sdb` to extend the volume group 

![alt text](../materials/resize.png)
### 7. Resize the logical volume as per need `sudo lvresize -r -L +5G /dev/mapper/fedora_vbox-root`
![alt text](../materials/finalimage.png)

### you can resize all available volume by using command `sudo lvresize -l +100%FREE`

