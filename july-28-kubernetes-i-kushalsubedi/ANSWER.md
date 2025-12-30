
## Kubernetes local setup 

**What is kubernetes?**
Kubernetes is an open-source platform designed to automate deploying, scaling, and operating application containers. it offers auto healing, load balancing, and scaling of applications. 

## Ways to set up Kubernetes locally
We can use different methods to set up kubernetes locally. Some methods are: 
- **Minikube**: A tool that runs a single-node Kubernetes cluster on your local machine. It is easy to set up and provides a good environment for development and testing.
- **Kubeadm**: A tool that helps you bootstrap a Kubernetes cluster. It is more suitable for production-like environments and allows you to create a multi-node cluster.
- **Kind**: A tool that runs Kubernetes clusters in Docker containers. It is useful for testing and development purposes.

## Setting up KUBEADM cluster 1 master 1 worker node. 

Kubeadm provide a way to create a local k8s cluster to create a kubeadm cluster we need to follow the steps given below.
### Prerequisites
- **VMs**: You need at least one VM for the master node and one for the worker node. Ensure that both VMs have a compatible OS (like Ubuntu 22.04 (Working) or CentOS or Fedora (require some additional steps)).
- **Container Runtime**: Install `containerd` as the container runtime on both nodes.
- **CNI Plugin**: Use Cilium as the CNI plugin for networking.

## Let us create a k8s cluster using kubeadm using vagrant and kvm/QEMU. 
### Step 1: Install Prerequisites
1. **Install Vagrant**: Install Vagrant on your machine. `sudo pacman -S vagrant` for arch based linux. 
2. **Install KVM/QEMU**: Ensure that KVM/QEMU is installed and configured on your machine. You can check if KVM is available by running  `lsmod | grep kvm`.
```bash
❯ lsmod | grep kvm
kvm_intel             434176  8
kvm                  1388544  5 kvm_intel
irqbypass              12288  1 kvm
❯

~/Desktop/Desktop/Fellow/july-28-kubernetes-i-kushalsubedi main
❯
```
 
**Follow the bash to install kvm on your machine**.
```bash
sudo pacman -S qemu libvirt virt-manager
sudo systemctl enable --now libvirtd
sudo usermod -aG libvirt $(whoami)
```
Vagrant script to create a VM with KVM/QEMU:

on `/home/kushal/vagrant-projects/k8s` create a file named `Vagrantfile` with the following content:

```ruby
VAGRANTFILE_API_VERSION = "2"

MASTER_NODES = {
  "master" => "192.168.209.50"
}

WORKER_NODES = {
"worker1" => "192.168.209.51"
}

Vagrant.configure(VAGRANTFILE_API_VERSION) do |config|
  config.vm.box = "generic/centos9s"
  config.vm.box_version = "4.3.12"

  (MASTER_NODES.merge(WORKER_NODES)).each do |name, ip|
    config.vm.define name do |node|
      node.vm.hostname = name
      node.vm.network "private_network", ip: ip, libvirt__network_name: "vagrant-libvirt"

      node.vm.provider :libvirt do |lv|
        lv.memory = name.start_with?("master") ? 2048 : 2048
        lv.cpus = name.start_with?("master") ? 2 : 2
      end
    end
  end
end
```
The above script creates 2 vms with 2GB ram and 2 CPUs each. The master node and the worker node are assigned static IPs in the private network. and they both run centos 9  generic.

### Apply the Vagrantfile
Run the following command to create the VMs:
```bash
vagrant up
```
after applying the vagrant file check the status of the vms using:
```bash
vagrant status
```
![alt text](/materials/image.png)

## Creating Kubeadm cluster. 
**SSH into master node**
```bash
vagrant ssh master
```
switch to root user
```bash
sudo su -
```
## Follow given script to setup kubeadm cluster.[Master only]
```bash
#!/bin/bash

# Disable SELinux
setenforce 0
sed -i 's/^SELINUX=enforcing$/SELINUX=permissive/' /etc/selinux/config

# Disable swap
swapoff -a
sed -i.bak '/ swap /s/^/#/' /etc/fstab

# Load kernel modules
modprobe overlay
modprobe br_netfilter

# Persist kernel module loading
cat <<EOF | sudo tee /etc/modules-load.d/k8s.conf
overlay
br_netfilter
EOF

# Set sysctl params
cat <<EOF | sudo tee /etc/sysctl.d/k8s.conf
net.bridge.bridge-nf-call-iptables  = 1
net.ipv4.ip_forward                 = 1
net.bridge.bridge-nf-call-ip6tables = 1
EOF

# Apply sysctl params
sysctl --system

# Disable firewalld
sudo systemctl disable --now firewalld

# Install containerd
sudo dnf -y install dnf-plugins-core
sudo yum-config-manager --add-repo https://download.docker.com/linux/centos/docker-ce.repo
sudo yum install -y containerd.io

# Configure containerd
sudo mkdir -p /etc/containerd
containerd config default | sudo tee /etc/containerd/config.toml
sudo sed -i 's/SystemdCgroup = false/SystemdCgroup = true/' /etc/containerd/config.toml
sudo systemctl enable --now containerd

# Add Kubernetes repo
cat <<EOF | sudo tee /etc/yum.repos.d/kubernetes.repo
[kubernetes]
name=Kubernetes
baseurl=https://pkgs.k8s.io/core:/stable:/v1.32/rpm/
enabled=1
gpgcheck=1
gpgkey=https://pkgs.k8s.io/core:/stable:/v1.32/rpm/repodata/repomd.xml.key
exclude=kubelet kubeadm kubectl cri-tools kubernetes-cni
EOF

# Install Kubernetes tools
sudo yum install -y kubelet kubeadm kubectl --disableexcludes=kubernetes
sudo systemctl enable --now kubelet

# Initialize Kubernetes (only on master/control-plane node)
kubeadm init --pod-network-cidr=10.1.0.0/16



# Install Cilium CLI
CILIUM_CLI_VERSION=$(curl -s https://raw.githubusercontent.com/cilium/cilium-cli/main/stable.txt)
CLI_ARCH=amd64
if [ "$(uname -m)" = "aarch64" ]; then CLI_ARCH=arm64; fi
curl -L --fail --remote-name-all https://github.com/cilium/cilium-cli/releases/download/${CILIUM_CLI_VERSION}/cilium-linux-${CLI_ARCH}.tar.gz{,.sha256sum}
sha256sum --check cilium-linux-${CLI_ARCH}.tar.gz.sha256sum
sudo tar xzvfC cilium-linux-${CLI_ARCH}.tar.gz /usr/bin
rm cilium-linux-${CLI_ARCH}.tar.gz{,.sha256sum}

#fix cilium
export KUBECONFIG=/etc/kubernetes/admin.conf

# Install Cilium CNI
cilium install

# Verify
kubectl get nodes -o wide
kubectl get pods -A -o wide
```
after running the above script. check the status of CNI
```bash
cilium status
```
![alt text](/materials/image-1.png)

NOw add a worker node to the cluster. 
**SSH into worker node**
```bash
vagrant ssh worker1
```
switch to root user
```bash 
sudo su -
```
## Follow given script For setup. [Worker only]
```bash
#!/bin/bash

# Disable SELinux
setenforce 0
sed -i 's/^SELINUX=enforcing$/SELINUX=permissive/' /etc/selinux/config

# Disable swap
swapoff -a
sed -i.bak '/ swap /s/^/#/' /etc/fstab

# Load kernel modules
modprobe overlay
modprobe br_netfilter

# Persist kernel module loading
cat <<EOF | sudo tee /etc/modules-load.d/k8s.conf
overlay
br_netfilter
EOF

# Set sysctl params
cat <<EOF | sudo tee /etc/sysctl.d/k8s.conf
net.bridge.bridge-nf-call-iptables  = 1
net.ipv4.ip_forward                 = 1
net.bridge.bridge-nf-call-ip6tables = 1
EOF

# Apply sysctl params
sysctl --system

# Disable firewalld
sudo systemctl disable --now firewalld

# Install containerd
sudo dnf -y install dnf-plugins-core
sudo yum-config-manager --add-repo https://download.docker.com/linux/centos/docker-ce.repo
sudo yum install -y containerd.io

# Configure containerd
sudo mkdir -p /etc/containerd
containerd config default | sudo tee /etc/containerd/config.toml
sudo sed -i 's/SystemdCgroup = false/SystemdCgroup = true/' /etc/containerd/config.toml
sudo systemctl enable --now containerd

# Add Kubernetes repo
cat <<EOF | sudo tee /etc/yum.repos.d/kubernetes.repo
[kubernetes]
name=Kubernetes
baseurl=https://pkgs.k8s.io/core:/stable:/v1.32/rpm/
enabled=1
gpgcheck=1
gpgkey=https://pkgs.k8s.io/core:/stable:/v1.32/rpm/repodata/repomd.xml.key
exclude=kubelet kubeadm kubectl cri-tools kubernetes-cni
EOF

# Install Kubernetes tools
sudo yum install -y kubelet kubeadm kubectl --disableexcludes=kubernetes
sudo systemctl enable --now kubelet
``` 
Now join the worker node to the master node.

on your master node run the following command to get the join command.
```bash 
kubeadm token create --print-join-command
```
```bash
kubeadm join 192.168.121.192:6443 --token cefbuh.2mc8ve3f83hv1cln --discovery-token-ca-cert-hash sha256:e42e105bbd9d49769c3b28a7c880832279624dd40122838c6e01e91d084f4424
```
after joining the worker node to the master node. check the status of the nodes.
```bash
kubectl get nodes -o wide
```
![alt text](/materials/image-2.png)

we can see that the worker node is in `Ready` state.

now create a sample nginx pod to test the cluster.
```bash
kubectl run nginx --/materials/image=nginx --port=80
```
check the status of the pod.
```bash
kubectl get pods -o wide
```
![alt text](/materials/image-3.png)

### Final architecture of the cluster
```mermaid 
graph TD
    subgraph "Master Node"
        ControlPlane[Control Plane<br/>API Server, etcd, Scheduler]
        CiliumMaster[Cilium Agent]
    end
    
    subgraph "Worker Node"
        Kubelet[Kubelet]
        CiliumWorker[Cilium Agent]
    end
    
    subgraph "Cilium CNI"
        CiliumOperator[Cilium Operator]
        PodNetwork[Pod Network<br/>10.0.0.0/16]
    end
    
    ControlPlane --> Kubelet
    CiliumOperator --> PodNetwork
    CiliumMaster --> PodNetwork
    CiliumWorker --> PodNetwork
    CiliumMaster -.-> CiliumWorker
    
    
    class ControlPlane,CiliumMaster master
    class Kubelet,CiliumWorker worker
    class CiliumOperator,PodNetwork cilium
```


