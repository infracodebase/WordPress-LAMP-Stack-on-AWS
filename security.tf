# Security Group for WordPress EC2 Instance
resource "aws_security_group" "wordpress" {
  name_prefix = "${var.project_name}-${var.environment}-wordpress-"
  vpc_id      = aws_vpc.main.id
  description = "Security group for WordPress LAMP stack instance"

  # HTTP access
  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = var.allowed_http_cidrs
  }

  # HTTPS access
  ingress {
    description = "HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = var.allowed_http_cidrs
  }

  # SSH access (restrict in production)
  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = var.allowed_ssh_cidrs
  }

  # All outbound traffic
  egress {
    description = "All outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-${var.environment}-wordpress-sg"
  }

  lifecycle {
    create_before_destroy = true
  }
}

# IAM Role for EC2 Instance (following least privilege principle)
resource "aws_iam_role" "wordpress_role" {
  name = "${var.project_name}-${var.environment}-wordpress-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })

  tags = {
    Name = "${var.project_name}-${var.environment}-wordpress-role"
  }
}

# IAM Policy for WordPress instance (minimal required permissions)
resource "aws_iam_role_policy" "wordpress_policy" {
  name = "${var.project_name}-${var.environment}-wordpress-policy"
  role = aws_iam_role.wordpress_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "arn:aws:logs:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:log-group:/aws/ec2/*"
      }
    ]
  })
}

# Instance Profile
resource "aws_iam_instance_profile" "wordpress_profile" {
  name = "${var.project_name}-${var.environment}-wordpress-profile"
  role = aws_iam_role.wordpress_role.name

  tags = {
    Name = "${var.project_name}-${var.environment}-wordpress-profile"
  }
}