# WordPress LAMP Stack on AWS

This Terraform configuration creates a well-architected WordPress instance with LAMP stack (Linux, Apache, MySQL/MariaDB, PHP) on AWS, following the [AWS Well-Architected Framework](https://docs.aws.amazon.com/wellarchitected/latest/framework/the-pillars-of-the-framework.html) principles.

## Architecture Overview

- **VPC**: /24 CIDR block with DNS support
- **Public Subnet**: /26 subnet for web-facing resources
- **EC2 Instance**: Amazon Linux 2023 with LAMP stack
- **Security Groups**: Least-privilege access rules
- **Elastic IP**: Consistent public IP address
- **IAM Role**: Minimal required permissions

## Well-Architected Framework Compliance

### 1. Operational Excellence
- Infrastructure as Code with Terraform
- Detailed CloudWatch monitoring enabled
- Comprehensive tagging strategy
- Health check endpoint (`/health.php`)

### 2. Security
- Encrypted EBS volumes
- IAM roles with least privilege
- Security groups with specific port access
- Sensitive variables marked as sensitive
- SSH access restriction capabilities

### 3. Reliability
- Elastic IP for consistent connectivity
- Availability zone placement
- Health monitoring capabilities
- Automated LAMP stack installation

### 4. Performance Efficiency
- Right-sized instance types (configurable)
- GP3 EBS volumes for cost-effective performance
- PHP OpCache enabled
- Apache optimizations

### 5. Cost Optimization
- Default t3.micro instance (Free Tier eligible)
- GP3 storage for better price/performance
- Resource tagging for cost allocation

### 6. Sustainability
- Efficient resource sizing
- Modern instance types with better performance per watt

## Prerequisites

1. AWS CLI configured with appropriate credentials
2. Terraform >= 1.0 installed
3. An AWS Key Pair (optional, for SSH access)

## Quick Start

1. **Clone and configure**:
   ```bash
   cp terraform.tfvars.example terraform.tfvars
   # Edit terraform.tfvars with your values
   ```

2. **Deploy**:
   ```bash
   terraform init
   terraform plan
   terraform apply
   ```

3. **Access WordPress**:
   - WordPress site: `http://<public-ip>`
   - Admin panel: `http://<public-ip>/wp-admin`
   - Health check: `http://<public-ip>/health.php`

## Configuration Variables

### Required Variables
- `key_name`: AWS Key Pair name for SSH access
- `db_password`: Secure password for WordPress database

### Network Configuration
- `vpc_cidr`: Must be a /24 network (default: `10.0.1.0/24`)
- `public_subnet_cidr`: Subnet within VPC CIDR (default: `10.0.1.0/26`)

### Security Configuration
- `allowed_ssh_cidrs`: IP ranges allowed SSH access
- `allowed_http_cidrs`: IP ranges allowed web access

## Security Best Practices

1. **Restrict SSH access**:
   ```hcl
   allowed_ssh_cidrs = ["your.public.ip/32"]
   ```

2. **Use strong database password**:
   ```hcl
   db_password = "your-very-secure-password-here"
   ```

3. **Enable AWS CloudTrail** (recommended for production)

4. **Set up automated backups** (consider AWS Backup service)

## Post-Deployment Steps

1. **Complete WordPress setup** via web interface
2. **Install SSL certificate** (Let's Encrypt recommended)
3. **Configure WordPress security plugins**
4. **Set up automated backups**
5. **Configure monitoring and alerting**

## Maintenance

- Regularly update WordPress core, themes, and plugins
- Monitor security group rules
- Review CloudWatch metrics and logs
- Keep AMI and packages updated

## Cleanup

To destroy all resources:
```bash
terraform destroy
```

## Support

For issues or improvements, please refer to:
- [Terraform AWS Provider Documentation](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [AWS Well-Architected Framework](https://docs.aws.amazon.com/wellarchitected/latest/framework/welcome.html)
- [WordPress Documentation](https://wordpress.org/support/)