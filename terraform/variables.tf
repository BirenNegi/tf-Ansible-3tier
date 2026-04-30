variable "aws_region" {
    description = "AWS region"
    default = "us-east-1"
}

variable "vpc_cidr" {
    default = "10.0.0.0/16"    
}

variable "key_name" {          # ← fixed case
    description = "EC2 Key Pair name"
    type        = string
    default = "aws-free-tier.pub"
}

variable "instance_type" {
    default = "t3.micro"
} 

variable "db_password" {
    description = "RDS master password"
    sensitive = true   # ← also fix: use boolean true, not string "true"
}