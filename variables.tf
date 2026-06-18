# ============================================================================
# AWS Provider Variables
# ============================================================================

variable "aws_region" {
  description = "AWS region where resources will be created"
  type        = string
  default     = "us-east-1"
}

# ============================================================================
# VPC & Network Variables
# ============================================================================

variable "vpc_cidr" {
  description = "CIDR block for the main VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "availability_zones" {
  description = "List of availability zones to use"
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b"]
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for public subnets"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "private_db_subnet_cidrs" {
  description = "CIDR blocks for private DB subnets"
  type        = list(string)
  default     = ["10.0.3.0/24", "10.0.4.0/24"]
}

# ============================================================================
# RDS (Database) Variables
# ============================================================================

variable "db_name" {
  description = "Name of the database to create"
  type        = string
  default     = "schooldb"
}

variable "db_username" {
  description = "Master username for RDS instance"
  type        = string
  default     = "admin"
  sensitive   = true
}

variable "db_password" {
  description = "Master password for RDS instance (minimum 8 characters, must include uppercase, lowercase, numbers, and special characters)"
  type        = string
  sensitive   = true
  validation {
    condition     = length(var.db_password) >= 8
    error_message = "Database password must be at least 8 characters long."
  }
}

variable "db_instance_class" {
  description = "RDS instance class (compute and memory capacity)"
  type        = string
  default     = "db.t4g.micro"
}

variable "db_allocated_storage" {
  description = "Allocated storage for RDS instance in GB"
  type        = number
  default     = 20
  validation {
    condition     = var.db_allocated_storage >= 20
    error_message = "Allocated storage must be at least 20 GB."
  }
}

variable "db_engine_version" {
  description = "MySQL engine version"
  type        = string
  default     = "8.0"
}

variable "db_identifier" {
  description = "Identifier for the RDS instance"
  type        = string
  default     = "school-db"
}

variable "rds_skip_final_snapshot" {
  description = "Skip final snapshot when destroying RDS instance"
  type        = bool
  default     = true
}

# ============================================================================
# EC2 Variables
# ============================================================================

variable "ec2_instance_type" {
  description = "Instance type for EC2 instance"
  type        = string
  default     = "t3.micro"
}

variable "ec2_key_name" {
  description = "Name of the EC2 Key Pair to use for SSH access"
  type        = string
  default     = "vcube-key"
}

variable "ec2_instance_name" {
  description = "Name tag for EC2 instance"
  type        = string
  default     = "dotnet-server"
}

variable "ami_name_pattern" {
  description = "Pattern for AMI name to search (Amazon Linux 2023)"
  type        = string
  default     = "al2023-ami-*"
}

variable "ami_owner_id" {
  description = "AWS account ID of AMI owner (Amazon)"
  type        = string
  default     = "137112412989"
}

# ============================================================================
# Security & Access Variables
# ============================================================================

variable "ssh_allowed_cidr" {
  description = "CIDR block allowed for SSH access to EC2 (your IP)"
  type        = string
  default     = "115.98.185.72/32"
  validation {
    condition     = can(cidrhost(var.ssh_allowed_cidr, 0))
    error_message = "Must be a valid CIDR block."
  }
}

# ============================================================================
# S3 Variables
# ============================================================================

variable "s3_bucket_name" {
  description = "Name of the S3 bucket for application artifacts"
  type        = string
  default     = "schoolapp-artifacts"
}

# ============================================================================
# Load Balancer Variables
# ============================================================================

variable "alb_name" {
  description = "Name of the Application Load Balancer"
  type        = string
  default     = "vcube-alb"
}

variable "target_group_name" {
  description = "Name of the ALB target group"
  type        = string
  default     = "vcube-tg"
}

variable "health_check_path" {
  description = "Health check path for target group"
  type        = string
  default     = "/Student/Login"
}

variable "alb_target_port" {
  description = "Port for ALB target group"
  type        = number
  default     = 80
}

# ============================================================================
# IAM Variables
# ============================================================================

variable "ec2_role_name" {
  description = "Name of the IAM role for EC2 instances"
  type        = string
  default     = "schoolapp-ec2-role"
}

variable "ec2_policy_name" {
  description = "Name of the S3 read policy for EC2"
  type        = string
  default     = "schoolapp-s3-read-policy"
}

variable "ec2_instance_profile_name" {
  description = "Name of the instance profile"
  type        = string
  default     = "schoolapp-ec2-profile"
}

# ============================================================================
# Tagging Variables
# ============================================================================

variable "project_name" {
  description = "Project name for resource tagging"
  type        = string
  default     = "schoolapp"
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "common_tags" {
  description = "Common tags applied to all resources"
  type        = map(string)
  default = {
    Project     = "SchoolApp"
    ManagedBy   = "Terraform"
    CreatedDate = "2026-06-18"
  }
}
