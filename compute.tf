# Generate random password for database if not provided
resource "random_password" "db_password" {
  count   = var.db_password == "" ? 1 : 0
  length  = 16
  special = true
}

locals {
  db_password = var.db_password != "" ? var.db_password : random_password.db_password[0].result
}

# WordPress EC2 Instance
resource "aws_instance" "wordpress" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = var.instance_type
  key_name               = var.key_name != "" ? var.key_name : null
  vpc_security_group_ids = [aws_security_group.wordpress.id]
  subnet_id              = aws_subnet.public.id
  iam_instance_profile   = aws_iam_instance_profile.wordpress_profile.name

  # User data script for LAMP stack installation
  user_data = templatefile("${path.module}/user-data.sh", {
    db_name     = var.db_name
    db_username = var.db_username
    db_password = local.db_password
  })

  # EBS root volume configuration (following cost optimization pillar)
  root_block_device {
    volume_type           = "gp3"
    volume_size           = 20
    encrypted             = true
    delete_on_termination = true

    tags = {
      Name = "${var.project_name}-${var.environment}-root-volume"
    }
  }

  # Enable detailed monitoring (operational excellence pillar)
  monitoring = true

  tags = {
    Name        = "${var.project_name}-${var.environment}-wordpress"
    Purpose     = "WordPress LAMP Stack"
    BackupDaily = "true"
    Environment = var.environment
  }

  lifecycle {
    create_before_destroy = true
  }
}

# Elastic IP for consistent public IP (reliability pillar)
resource "aws_eip" "wordpress" {
  instance = aws_instance.wordpress.id
  domain   = "vpc"

  tags = {
    Name = "${var.project_name}-${var.environment}-wordpress-eip"
  }

  depends_on = [aws_internet_gateway.main]
}