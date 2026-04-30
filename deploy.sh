#!/bin/bash

# Enable detailed logging
set -e          # exit on error
set -x          # print each command before executing

# Log file with timestamp
LOG_FILE="deploy-$(date +%Y%m%d-%H%M%S).log"

# Redirect all output (stdout and stderr) to both console and log file
exec > >(tee -a "$LOG_FILE") 2>&1

echo "=========================================="
echo "🚀 Deployment started at $(date)"
echo "=========================================="

# Step 1: Terraform
echo "📍 [1/4] Initializing Terraform..."
cd terraform
terraform init

echo "📍 [2/4] Applying Terraform plan..."
terraform apply -auto-approve

# Step 2: Fetch outputs
echo "📍 [3/4] Fetching outputs for Ansible..."
export RDS_ENDPOINT=$(terraform output -raw rds_endpoint)
export RDS_PASSWORD=$(terraform output -raw rds_password)
export APP_IP=$(terraform output -json app_private_ip | jq -r .)

echo "   → RDS_ENDPOINT = $RDS_ENDPOINT"
echo "   → APP_IP = $APP_IP"
# Password not echoed for security

# Step 3: Ansible
echo "📍 [4/4] Running Ansible playbooks..."
cd ../ansible

# Show which hosts Ansible will target (dry-run inventory)
echo "   → Dynamic inventory hosts:"
ansible-inventory --list | jq '.[] | select(.hosts) | .hosts' || true

echo "   → Configuring web servers..."
ansible-playbook playbooks/web.yml -e "app_server_ip=$APP_IP" -v

echo "   → Configuring app servers..."
ansible-playbook playbooks/app.yml -v

# Step 4: Final output
cd ../terraform
echo "=========================================="
echo "✅ Deployment completed at $(date)"
echo "🌐 ALB DNS Name: $(terraform output -raw alb_dns_name)"
echo "📄 Full log saved to: $LOG_FILE"
echo "=========================================="