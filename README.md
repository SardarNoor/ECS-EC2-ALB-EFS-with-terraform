

# **ECS Cluster on EC2 with ALB, EFS, and CloudWatch Logging (Terraform Project)**

This project provisions a fully functional, production-style ECS Cluster running on EC2 instances, fronted by an Application Load Balancer (ALB), backed by Amazon EFS for persistent storage, and monitored through CloudWatch Logs.
The entire infrastructure is deployed using **Terraform** with a modular structure.

---

## **Architecture Diagram**



![Architecture Diagram](./ECS%20EC2\(ALB+EFS\).png)

---

# **Project Overview**

This project builds the following AWS infrastructure:

* A custom **VPC** with public & private subnets
* An **ECS Cluster (EC2 Launch Type)** with EC2 instances registered as container instances
* A **Load Balanced Nginx application** using an ALB
* **EFS mounted inside ECS containers** for persistent storage
* Complete **IAM roles & policies** for ECS, EC2, ALB, CloudWatch, and EFS
* **CloudWatch Logs** for both the ECS tasks and EC2 instances
* Deployed and managed fully through **Terraform modules**

---

# **Infrastructure Components**

### **1. VPC and Networking**

* Custom VPC (10.0.0.0/16)
* Two public subnets (multi-AZ)
* Internet Gateway & Route Tables
* Public subnets used for both ALB and ECS EC2 instances
* Security groups for:

  * ALB
  * ECS EC2 instances
  * EFS

### **2. ECS Cluster (EC2 Launch Type)**

* Created via Terraform (EC2 capacity, not Fargate)
* EC2 instances register automatically using user_data
* Nginx container deployed through ECS Task Definition
* CloudWatch log configuration baked into the task

### **3. Application Load Balancer (ALB)**

* Internet-facing
* Listener on port 80
* ALB → ECS EC2 using instance-target mode
* Health checks added (HTTP /)

### **4. EFS for Persistent Storage**

* EFS filesystem + mount targets
* Access Point used for secure directory mount
* ECS task mounts EFS at `/usr/share/nginx/html`
* Proper NFS inbound rules configured

### **5. IAM Roles**

* ECS Instance Role
* ECS Task Execution Role
* Policies: ECR pull, CloudWatch logs, EFS mount, ECS service interactions, etc.

### **6. Monitoring**

* CloudWatch log groups for:

  * ECS task logs
  * /var/log/cloud-init from EC2
* Logs streamed automatically from Nginx container

---

# **Project Structure**

 Terraform folder structure:

```
├── main.tf
├── variables.tf
├── outputs.tf
├── backend.tf
├── modules/
│   ├── vpc/
│   ├── security-groups/
│   ├── ecs-cluster/
│   ├── ec2/
│   ├── efs/
│   ├── alb/
│   └── iam/
└── ECS EC2(ALB+EFS).png
```

---

# **How to Deploy**

### **1. Initialize Terraform**

```
terraform init
```

### **2. Validate configuration**

```
terraform validate
```

### **3. Plan the infrastructure**

```
terraform plan
```

### **4. Apply**

```
terraform apply -auto-approve
```

After deployment, Terraform outputs:

* ALB DNS
* ECS Cluster name
* EC2 instance IDs
* EFS ID

Open ALB DNS in a browser → You should see the Nginx welcome page.

---

# **Troubleshooting Summary**

Key issues faced during the project:

### **1. ALB DNS Timeout**

* ALB and ECS looked healthy but browser timed out
* Root cause: EFS SG didn’t allow NFS (2049) from ECS SG
* Fix: Add rule — EFS SG inbound: 2049 from ECS SG

### **2. Tasks not mounting EFS**

* Wrong direction SG rule added for testing
* Fix: Only EFS needs inbound rule

### **3. ECS instances slow to register**

* ECS agent takes time on first boot
* Fix: Verified user_data & instance profile, waited 1–2 minutes

### **4. CloudWatch logs empty**

* Missing task execution role policy
* Fix: Attach “AmazonECSTaskExecutionRolePolicy”

---

# **What This Project Demonstrates**

* Real-world ECS on EC2 deployment
* Proper use of ALB, ECS, EC2, and EFS together
* Using Terraform modular structure for production-like workflows
* Debugging complex multi-service AWS interactions
* IAM roles designed for ECS clusters
* Nginx container running with persistent storage and logs

---


