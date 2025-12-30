## Assignment 1 : _virtualization_
### Date: 2025-06-11
### submitted by: Kushal subedi

---

## 1. Install Type 2 Hypervisor in your local machine
Installed Oracle Virtualbox in my Linux system
![alt text](../materials/VirtualBox.png)

## 2. Create a virtual machine in that hypervisor & install Proxmox on it
### To create virtual box with in that hypervisor i have followed following steps 
### - create a New instance and gave name to it 
### - Allocate Hardware resources like CPU RAM and Storage 
![alt text](../materials/Proxmox_vm.png)

### - Install Proxmox on the created virtual machine by using the ISO image of Proxmox VE.


## 3. Network configuration in Proxmox
### The network configuration was done by using NAT network adapter in Proxmox. This allows the virtual machine to access the internet through the host machine's network connection. with port forwarding enabled.
### ![alt text](../materials/NAT.png)
### It can also be done by using bridged adapter, which allows the virtual machine to connect directly to the host's network.

## 4. Add ISO image of Proxmox to the virtual machine

## 5. Access Proxmox UI from the local host machine
![alt text](../materials/Proxmox.png)
![alt text](../materials/web-access.png)



## 6. Create another virtual machine inside Proxmox

### - go to Proxmox web interface
### - Click on "Create VM"
### - Choose a name for the VM
### - Select the ISO image for required operating system (in this case, Fedora)
![alt text](../materials/virtual-machine.png)

### 7. Install Fedora in Proxmox
![alt text](../materials/fedora-installation.png)

![alt text](../materials/summary-proxmox-fedora.png)
![alt text](../materials/fedora-proxmox-install.png)

### Follow the installation steps as per the Fedora installation guide.

## 8. Check internet connection in Proxmox virtual machine 
![alt text](../materials/ping-proxmox.png)

## problem faced and Solution Findings 

### - Due to low RAM and CPU allocation, the Proxmox VM was very slow and unresponsive 
### - The installation of Fedora took a long time due to the limited resources allocated to the Proxmox VM.
### - In the VM i Tried to install the Fedora workstation but due to some Iso related issues i was not able to install it. So i had to use the Fedora server iso to install the fedora in Proxmox VM.
### - The network configuration was not working properly initially, but after changing the network adapter to NAT and enabling port forwarding, it started working.

## [Task2: Extend root volume in Fedora using logical volume mount](./task2.md)

