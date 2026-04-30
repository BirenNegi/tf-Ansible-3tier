output "web_public_ips" {
  value = aws_instance.web[*].public_ip
}

output "app_private_ip" {
  value = aws_instance.app.private_ip
}

output "rds_endpoint" {
  value = aws_db_instance.main.endpoint
}

output "rds_password" {
  value     = random_password.db_master.result
  sensitive = true
}

output "alb_dns_name" {
  value = aws_lb.web.dns_name
}