# General Configuration
variable "aws_region" {
  description = "AWS region for resources"
  type        = string
  default     = "us-west-2"
}

variable "environment" {
  description = "Environment name (e.g., dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "project_name" {
  description = "Name of the project"
  type        = string
  default     = "wordpress-lamp"
}

# Networking
variable "vpc_cidr" {
  description = "CIDR block for VPC (/24 network)"
  type        = string
  default     = "10.0.1.0/24"

  validation {
    condition     = can(regex("^([0-9]{1,3}\\.){3}[0-9]{1,3}/24$", var.vpc_cidr))
    error_message = "VPC CIDR must be a /24 network."
  }
}

variable "public_subnet_cidr" {
  description = "CIDR block for public subnet"
  type        = string
  default     = "10.0.1.0/26" # Supports up to 62 hosts
}

# EC2 Configuration
variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "key_name" {
  description = "Name of the AWS key pair for EC2 access"
  type        = string
  default     = ""
}

# Database Configuration
variable "db_name" {
  description = "WordPress database name"
  type        = string
  default     = "wordpress"
}

variable "db_username" {
  description = "WordPress database username"
  type        = string
  default     = "wpuser"
}

variable "db_password" {
  description = "WordPress database password"
  type        = string
  sensitive   = true
  default     = ""
}

# Security
variable "allowed_ssh_cidrs" {
  description = "List of CIDR blocks allowed to SSH"
  type        = list(string)
  default     = ["0.0.0.0/0"] # Restrict this in production
}

variable "allowed_http_cidrs" {
  description = "List of CIDR blocks allowed HTTP/HTTPS access"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}