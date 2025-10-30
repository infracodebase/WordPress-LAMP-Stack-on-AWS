# Network Information
output "vpc_id" {
  description = "ID of the VPC"
  value       = aws_vpc.main.id
}

output "vpc_cidr_block" {
  description = "CIDR block of the VPC"
  value       = aws_vpc.main.cidr_block
}

output "public_subnet_id" {
  description = "ID of the public subnet"
  value       = aws_subnet.public.id
}

# WordPress Instance Information
output "wordpress_public_ip" {
  description = "Public IP address of the WordPress instance"
  value       = aws_eip.wordpress.public_ip
}

output "wordpress_private_ip" {
  description = "Private IP address of the WordPress instance"
  value       = aws_instance.wordpress.private_ip
}

output "wordpress_instance_id" {
  description = "ID of the WordPress EC2 instance"
  value       = aws_instance.wordpress.id
}

# Access Information
output "wordpress_url" {
  description = "URL to access WordPress site"
  value       = "http://${aws_eip.wordpress.public_ip}"
}

output "wordpress_admin_url" {
  description = "URL to access WordPress admin panel"
  value       = "http://${aws_eip.wordpress.public_ip}/wp-admin"
}

output "ssh_command" {
  description = "SSH command to connect to the instance"
  value       = var.key_name != "" ? "ssh -i ~/.ssh/${var.key_name}.pem ec2-user@${aws_eip.wordpress.public_ip}" : "No key pair specified - SSH access not configured"
}

# Database Information
output "database_name" {
  description = "WordPress database name"
  value       = var.db_name
}

output "database_username" {
  description = "WordPress database username"
  value       = var.db_username
}

# Health Check
output "health_check_url" {
  description = "Health check endpoint"
  value       = "http://${aws_eip.wordpress.public_ip}/health.php"
}

# Security Group
output "security_group_id" {
  description = "ID of the WordPress security group"
  value       = aws_security_group.wordpress.id
}