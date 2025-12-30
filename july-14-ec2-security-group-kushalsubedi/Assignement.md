# 📘 Assignment 1: EC2 Instance Launch and Security

## 🎯 Objective
Launch a secure EC2 instance with user data, proper IAM, and connectivity settings.

---

## ✅ Tasks

1. **Launch a t2.micro instance** using a custom AMI.

2. **Attach a Security Group** that:
   - Allows **SSH (port 22)** from **your IP only**.
   - Allows **HTTP (port 80)** from **anywhere**.

3. **Use User Data** to:
   - Install **Nginx** or **Apache** web server.
   - Display **“Hello from EC2”** on the homepage.

4. **Connect to the EC2 instance** using your preferred method (SSH, EC2 Instance Connect, etc.).

---

## 📷 Provide the following:

- ✅ **Screenshot** of the EC2 instance connect terminal.
- ✅ Output of:
  ```bash
  curl localhost
  curl <public-ip>
---
# 📘 Assignment 2: EBS Volume Encryption and Management

## 🎯 Objective
Create and manage EBS volumes with encryption using AWS KMS.

---

## ✅ Tasks

1. **Create a new EBS volume**:
   - Type: `gp3`
   - Size: `10 GiB`
   - **Encryption**: Enabled using a **Customer-Managed KMS Key (CMK)**

2. **Attach** the volume to your **EC2 instance**.

3. **Format** the volume and **mount** it to `/data`.

4. **Create a test file** in the mounted directory.

---

## 📷 Show the following:

- ✅ **Key policy** attached to the **Customer-Managed KMS Key (CMK)**
- ✅ **Volume encryption status** from AWS Console or CLI
- ✅ **Screenshot of `df -h`** showing the mounted volume

---
# 📘 Assignment 3: EC2 Setup and Encrypted EBS Volume

---

## 🅰️ Part A — EC2 Instance Setup (Assignment 1)

### 🔐 Create a Security Group that:
- Allows **SSH (port 22)** access **only from your IP**
- Allows **HTTP (port 80)** access from **anywhere** (`0.0.0.0/0`)

### 🖥️ Provision an EC2 Instance with:
- **Instance Type**: `t2.micro`
- **AMI**: Amazon Linux 2 (or Ubuntu)
- Attach the **security group** you created
- **No SSH key pair** (connect using **EC2 Instance Connect** only)

### 📦 Use User Data to:
- Install **Nginx** or **Apache**
- Serve a **custom welcome message** on the home page  
  _Example_: `"Hello from EC2 via Terraform!"`

### 🌐 Output:
- The **public IP** of the EC2 instance

---

## 🅱️ Part B — Encrypted EBS Volume (Assignment 2)

### 🔐 Create a Customer-Managed KMS Key:
- Enable **automatic key rotation**

### 💾 Attach an EBS Volume to Your EC2 Instance:
- **Size**: `10 GiB`
- **Volume Type**: `gp3`
- **Enable encryption** using the **KMS key** you created

### ⚙️ Mount and Initialize:
- Mount the volume on the instance at `/data`  
  (_via user data or manual SSH_)
- Create a **sample file** in `/data`

---

