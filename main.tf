# WordPress LAMP Stack Infrastructure
# This file serves as the main entry point and documents the overall architecture

locals {
  common_tags = {
    Project      = var.project_name
    Environment  = var.environment
    ManagedBy    = "Terraform"
    Architecture = "WordPress-LAMP"
    CreatedDate  = formatdate("YYYY-MM-DD", timestamp())
  }
}

# Note: All resources are organized in separate files:
# - providers.tf: Provider configuration
# - variables.tf: Input variables
# - data.tf: Data sources
# - networking.tf: VPC, subnets, routing
# - security.tf: Security groups, IAM roles
# - compute.tf: EC2 instance, EIP
# - outputs.tf: Output values