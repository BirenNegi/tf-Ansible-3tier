# 🏗️ Terraform + Ansible 3‑Tier AWS Project

This project provisions a **3‑tier architecture** on AWS using **Terraform** for infrastructure and **Ansible** for configuration management.

## 📐 Architecture

| Tier | AWS Resources |
|------|----------------|
| **Web** | Public subnets, Application Load Balancer (ALB), 2 EC2 instances running nginx (reverse proxy) |
| **App** | Private subnet, 1 EC2 instance running a Node.js app (Express + MySQL) |
| **Database** | Private subnet, RDS MySQL (single instance, no Multi‑AZ for simplicity) |

All resources live inside a custom **VPC** with public/private subnets across 2 Availability Zones, a NAT Gateway, and proper security groups.

---

## 🚀 Prerequisites

- **AWS CLI** configured (`aws configure`) with credentials that have permissions to create VPC, EC2, RDS, ALB, etc.  
  (For testing, you can use `AmazonEC2FullAccess` + `AmazonRDSFullAccess` + `ElasticLoadBalancingFullAccess`)
- **Terraform** (≥ 1.0)
- **Ansible** (≥ 2.9)
- **jq** (for parsing Terraform outputs in the deploy script)
- **SSH key pair** in AWS (the public key). The private key must be available on your local machine.

---

## 📁 Project Structure
.
├── deploy.sh # Orchestrates Terraform + Ansible
├── terraform/
│ ├── main.tf # VPC, subnets, EC2, RDS, ALB
│ ├── variables.tf
│ ├── outputs.tf
│ └── terraform.tfvars # Your variables (do not commit secrets!)
├── ansible/
│ ├── ansible.cfg
│ ├── inventory/
│ │ ├── aws_dynamic.yml # Dynamic inventory (optional)
│ │ └── static.ini # Static inventory (fallback)
│ ├── playbooks/
│ │ ├── web.yml
│ │ └── app.yml
│ └── roles/
│ ├── web/ # nginx reverse proxy
│ └── app/ # Node.js + PM2 + RDS connection
└── scripts/
└── generate_inventory.sh (optional)

text

---

## ⚙️ Setup

### 1. Clone the repository

```bash
git clone <your-repo-url>
cd tf-Ansible-3tier
2. Configure variables
Edit terraform/terraform.tfvars:

hcl
aws_region     = "us-east-1"
key_name       = "your-key-pair-name"   # must already exist in AWS
instance_type  = "t3.micro"
db_password    = "YourStrongPassword123"
3. (Optional) Prepare a static inventory
If dynamic inventory doesn’t work for you (e.g., WSL issues), create a static inventory:

bash
cat > ansible/inventory/static.ini <<EOF
[web]
web-0 ansible_host=<web1-public-ip>
web-1 ansible_host=<web2-public-ip>

[app]
app-0 ansible_host=<app-private-ip>

[all:vars]
ansible_user=ec2-user
ansible_ssh_private_key_file=~/.ssh/your-key.pem
ansible_python_interpreter=/usr/bin/python3
EOF
Then set inventory = inventory/static.ini in ansible/ansible.cfg.

4. Make the deploy script executable
bash
chmod +x deploy.sh
🚀 Deployment
Run the single command:

bash
./deploy.sh
This will:

Run terraform init and terraform apply (creates all AWS resources).

Export outputs (RDS endpoint, app private IP, etc.).

Run Ansible playbooks to configure web and app servers.

Show the ALB DNS name when finished.

What happens under the hood
Terraform: Creates VPC, subnets, IGW, NAT, security groups, ALB, EC2 instances, RDS.

Ansible:

On web servers: installs nginx, sets up a reverse proxy to the app server (http://<app-ip>:3000).

On app server: installs Node.js, copies the sample Express app, installs dependencies, creates .env file with RDS credentials, starts the app with PM2.

🌐 Access the Application
After deployment, the script outputs the ALB DNS name:

text
alb_dns_name = "web-alb-xxxxx.us-east-1.elb.amazonaws.com"
Open http://<alb-dns-name> in your browser. You should see:

Hello from 3‑tier app! Backend connected to RDS.

🧹 Clean Up
To avoid ongoing AWS charges, destroy all resources:

bash
cd terraform
terraform destroy -auto-approve
🔁 Upgrading to Production
This project is a learning/development setup. For production, consider these improvements:

Replace hardcoded EC2 counts with Auto Scaling Groups.

Use Packer to bake AMIs (immutable infrastructure).

Store secrets in AWS Secrets Manager or Parameter Store.

Add a bastion host for SSH access to private instances.

Enable Multi‑AZ for RDS.

Set up proper CI/CD (GitHub Actions / GitLab CI) with terraform plan on pull requests.

📝 Troubleshooting
Issue	Solution
jq: command not found	Install jq: sudo apt install jq (Ubuntu) or brew install jq (macOS)
No inventory was parsed	Use static inventory (see Step 3 under Setup)
role 'web' not found	Ensure ansible.cfg has roles_path = roles and you are in the ansible/ directory when running playbooks
Permission denied (publickey)	Check your private key path in ansible.cfg and that the key matches the EC2 key pair
RDS connection refused	Confirm the app security group allows port 3306 from the app security group, and that the app’s .env file has the correct endpoint
📄 License
This project is for educational purposes. Use at your own risk.

text

Feel free to adjust the key paths and any AWS-specific details. This README gives anyone a clear guide to deploy, understand, and later upgrade your 3‑tier setup.
