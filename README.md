# 🏗️ Terraform + Ansible 3-Tier AWS Project

A production-style **3-tier architecture** on AWS provisioned with **Terraform** and configured with **Ansible**.

---

## 📐 Architecture Overview

```
Internet
   │
   ▼
[Application Load Balancer]  ← Public Subnets (2 AZs)
   │
   ▼
[Web Tier]  nginx (reverse proxy)  ← 2 x EC2 (Public Subnets)
   │
   ▼
[App Tier]  Node.js / Express      ← 1 x EC2 (Private Subnet)
   │
   ▼
[Database Tier]  RDS MySQL         ← Private Subnet
```

| Tier     | AWS Resources                                              |
|----------|------------------------------------------------------------|
| Web      | Public subnets, ALB, 2× EC2 running nginx (reverse proxy) |
| App      | Private subnet, 1× EC2 running Node.js (Express + MySQL)  |
| Database | Private subnet, RDS MySQL (single instance)               |

All resources live inside a **custom VPC** with public/private subnets across **2 Availability Zones**, a NAT Gateway, and scoped security groups.

---

## 🚀 Prerequisites

| Tool | Version | Notes |
|------|---------|-------|
| AWS CLI | any | Configured via `aws configure` |
| Terraform | ≥ 1.0 | |
| Ansible | ≥ 2.9 | |
| jq | any | For parsing Terraform outputs |
| SSH Key Pair | — | Must already exist in AWS; private key on local machine |

> **Minimum IAM permissions:** `AmazonEC2FullAccess` + `AmazonRDSFullAccess` + `ElasticLoadBalancingFullAccess`

---

## 📁 Project Structure

```
.
├── deploy.sh                        # Orchestrates Terraform + Ansible
├── terraform/
│   ├── main.tf                      # VPC, subnets, EC2, RDS, ALB
│   ├── variables.tf
│   ├── outputs.tf
│   └── terraform.tfvars             # ⚠️ Do NOT commit secrets!
├── ansible/
│   ├── ansible.cfg
│   ├── inventory/
│   │   ├── aws_dynamic.yml          # Dynamic inventory (optional)
│   │   └── static.ini               # Static inventory (fallback)
│   ├── playbooks/
│   │   ├── web.yml
│   │   └── app.yml
│   └── roles/
│       ├── web/                     # nginx reverse proxy
│       └── app/                     # Node.js + PM2 + RDS connection
└── scripts/
    └── generate_inventory.sh        # (optional)
```

---

## ⚙️ Setup

### 1. Clone the Repository

```bash
git clone <your-repo-url>
cd tf-Ansible-3tier
```

### 2. Configure Variables

Edit `terraform/terraform.tfvars`:

```hcl
aws_region     = "us-east-1"
key_name       = "your-key-pair-name"   # must already exist in AWS
instance_type  = "t3.micro"
db_password    = "YourStrongPassword123"
```

### 3. (Optional) Prepare a Static Inventory

If dynamic inventory doesn't work (e.g., WSL environments), create a static inventory:

```bash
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
```

Then update `ansible/ansible.cfg`:

```ini
inventory = inventory/static.ini
```

### 4. Make the Deploy Script Executable

```bash
chmod +x deploy.sh
```

---

## 🚀 Deployment

Run the single command:

```bash
./deploy.sh
```

### What Happens Under the Hood

**Terraform** provisions:
- VPC, subnets, Internet Gateway, NAT Gateway
- Security groups, ALB, EC2 instances, RDS

**Ansible** configures:
- **Web servers** — installs nginx, sets up reverse proxy to `http://<app-ip>:3000`
- **App server** — installs Node.js, copies Express app, creates `.env` with RDS credentials, starts app with PM2

---

## 🌐 Accessing the Application

After deployment, the script outputs the ALB DNS name:

```
alb_dns_name = "web-alb-xxxxx.us-east-1.elb.amazonaws.com"
```

Open `http://<alb-dns-name>` in your browser. You should see:

```
Hello from 3-tier app! Backend connected to RDS.
```

---

## 🧹 Clean Up

To avoid ongoing AWS charges:

```bash
cd terraform
terraform destroy -auto-approve
```

---

## 🔁 Upgrading to Production

This project is a learning/development setup. For production, consider:

- Replace hardcoded EC2 counts with **Auto Scaling Groups**
- Use **Packer** to bake AMIs (immutable infrastructure)
- Store secrets in **AWS Secrets Manager** or **Parameter Store**
- Add a **bastion host** for SSH access to private instances
- Enable **Multi-AZ** for RDS
- Set up **CI/CD** (GitHub Actions / GitLab CI) with `terraform plan` on pull requests

---

## 📝 Troubleshooting

| Issue | Solution |
|-------|----------|
| `jq: command not found` | `sudo apt install jq` (Ubuntu) or `brew install jq` (macOS) |
| `No inventory was parsed` | Use static inventory (see Setup → Step 3) |
| `role 'web' not found` | Ensure `ansible.cfg` has `roles_path = roles` and run playbooks from the `ansible/` directory |
| `Permission denied (publickey)` | Check private key path in `ansible.cfg` and confirm it matches the EC2 key pair |
| `RDS connection refused` | Confirm app security group allows port `3306` from app SG, and `.env` has the correct RDS endpoint |

---

## 📄 License

This project is for **educational purposes**. Use at your own risk.