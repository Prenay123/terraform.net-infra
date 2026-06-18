# Terraform Infrastructure - School Application

A production-ready Terraform configuration for deploying a school application on AWS with proper separation of concerns, variables, and security best practices.

## 📁 Project Structure

```
.
├── variables.tf              # All variable definitions
├── terraform.tfvars.example  # Example configuration file (DO NOT use directly)
├── .gitignore               # Git ignore patterns (secrets protection)
├── provider.tf              # AWS provider configuration
├── vpc.tf                   # VPC, subnets, internet gateway
├── security-groups.tf       # Security group definitions
├── ec2.tf                   # EC2 instance configuration
├── rds.tf                   # RDS database configuration
├── s3.tf                    # S3 bucket for artifacts
├── alb.tf                   # Application Load Balancer
├── iam.tf                   # IAM roles and policies
├── outputs.tf               # Output values
├── userdata.sh              # EC2 user data script
└── README.md                # This file
```

## 🔐 Security & Variables Management

### Password Management (CRITICAL!)

The database password is defined as a **sensitive variable** and should NEVER be hardcoded in version control.

**Three ways to provide the database password:**

#### Option 1: Using `terraform.tfvars` (Recommended for local development)

1. Copy the example file:
   ```bash
   cp terraform.tfvars.example terraform.tfvars
   ```

2. Edit `terraform.tfvars` and set your values:
   ```hcl
   db_password = "YourSecurePassword123!"
   ssh_allowed_cidr = "YOUR_IP/32"
   ```

3. **IMPORTANT:** `terraform.tfvars` is listed in `.gitignore` and will NOT be committed

#### Option 2: Using Command Line (For CI/CD)

```bash
terraform apply -var="db_password=YourSecurePassword123!" -var="ssh_allowed_cidr=YOUR_IP/32"
```

#### Option 3: Using Environment Variables (For CI/CD)

```bash
export TF_VAR_db_password="YourSecurePassword123!"
export TF_VAR_ssh_allowed_cidr="YOUR_IP/32"
terraform apply
```

### Password Requirements

- Minimum 8 characters
- Must include uppercase, lowercase, numbers, and special characters
- Example: `MySecurePass@123`

## 📋 Configuration

### Quick Start

1. **Initialize Terraform:**
   ```bash
   terraform init
   ```

2. **Create configuration file:**
   ```bash
   cp terraform.tfvars.example terraform.tfvars
   ```

3. **Edit `terraform.tfvars`** with your values:
   ```hcl
   aws_region                  = "us-east-1"
   vpc_cidr                    = "10.0.0.0/16"
   availability_zones          = ["us-east-1a", "us-east-1b"]
   
   # Database Configuration
   db_name                     = "schooldb"
   db_username                 = "admin"
   db_password                 = "YourSecurePassword123!"  # ⚠️ CHANGE THIS!
   
   # Security
   ssh_allowed_cidr            = "YOUR_IP/32"  # ⚠️ CHANGE THIS!
   
   # EC2
   ec2_key_name                = "your-key-pair-name"
   ```

4. **Validate configuration:**
   ```bash
   terraform validate
   ```

5. **Plan deployment:**
   ```bash
   terraform plan -out=tfplan
   ```

6. **Apply configuration:**
   ```bash
   terraform apply tfplan
   ```

## 📊 Variables Reference

### AWS Configuration

| Variable | Description | Default | Type |
|----------|-------------|---------|------|
| `aws_region` | AWS region | `us-east-1` | string |

### VPC & Network

| Variable | Description | Default | Type |
|----------|-------------|---------|------|
| `vpc_cidr` | VPC CIDR block | `10.0.0.0/16` | string |
| `availability_zones` | List of AZs | `["us-east-1a", "us-east-1b"]` | list(string) |
| `public_subnet_cidrs` | Public subnet CIDRs | `["10.0.1.0/24", "10.0.2.0/24"]` | list(string) |
| `private_db_subnet_cidrs` | Private DB subnet CIDRs | `["10.0.3.0/24", "10.0.4.0/24"]` | list(string) |

### Database (RDS)

| Variable | Description | Default | Type | Sensitive |
|----------|-------------|---------|------|-----------|
| `db_name` | Database name | `schooldb` | string | - |
| `db_username` | Master username | `admin` | string | ✓ |
| `db_password` | Master password | - | string | ✓ |
| `db_instance_class` | Instance type | `db.t4g.micro` | string | - |
| `db_allocated_storage` | Storage in GB | `20` | number | - |
| `db_engine_version` | MySQL version | `8.0` | string | - |
| `db_identifier` | Instance identifier | `school-db` | string | - |

### EC2

| Variable | Description | Default | Type |
|----------|-------------|---------|------|
| `ec2_instance_type` | Instance type | `t3.micro` | string |
| `ec2_key_name` | Key pair name | `vcube-key` | string |
| `ec2_instance_name` | Instance name tag | `dotnet-server` | string |

### Security

| Variable | Description | Default | Type |
|----------|-------------|---------|------|
| `ssh_allowed_cidr` | SSH access CIDR | `115.98.185.72/32` | string |

### S3

| Variable | Description | Default | Type |
|----------|-------------|---------|------|
| `s3_bucket_name` | Bucket name | `schoolapp-artifacts` | string |

### Load Balancer

| Variable | Description | Default | Type |
|----------|-------------|---------|------|
| `alb_name` | ALB name | `vcube-alb` | string |
| `target_group_name` | Target group name | `vcube-tg` | string |
| `health_check_path` | Health check path | `/Student/Login` | string |

## 📤 Outputs

After applying the configuration, these outputs are available:

```bash
# View all outputs
terraform output

# View specific output
terraform output alb_dns
terraform output rds_endpoint
terraform output ec2_public_ip
```

Key outputs:
- `alb_dns` - Load balancer URL
- `rds_endpoint` - Database endpoint
- `ec2_public_ip` - EC2 instance IP
- `s3_bucket_name` - S3 bucket name
- `vpc_id` - VPC identifier

## 🛡️ Best Practices Implemented

✅ **Sensitive Data Handling**
- Database password marked as sensitive
- Sensitive outputs hidden from logs
- Terraform state file contains secrets (use remote state in production)

✅ **Modularity**
- Separated concerns (networking, compute, database, etc.)
- Centralized variable management
- Reusable configurations via variables

✅ **Security**
- `.gitignore` prevents secrets from being committed
- SSH access restricted to specific CIDR blocks
- RDS not publicly accessible
- Security groups follow least privilege principle

✅ **Tagging**
- Common tags applied to all resources
- Easy resource tracking and cost allocation
- Consistent naming conventions

✅ **Validation**
- Input validation for sensitive values
- CIDR block validation for network configurations
- Password complexity requirements

## 🚀 Deployment Scenarios

### Development Environment
```hcl
environment = "dev"
rds_skip_final_snapshot = true
```

### Staging/Production
```hcl
environment = "prod"
rds_skip_final_snapshot = false
db_allocated_storage = 100
db_instance_class = "db.t3.small"
```

## 🔄 State Management

The current setup stores state locally (`.tfstate` files).

**For Production:**
1. Use remote state (S3 + DynamoDB)
2. Enable state encryption
3. Restrict state file access

Example remote backend:
```hcl
terraform {
  backend "s3" {
    bucket         = "terraform-state-bucket"
    key            = "schoolapp/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "terraform-lock"
  }
}
```

## 📝 Common Tasks

### Update Database Password
```bash
terraform apply -var="db_password=NewPassword123!"
```

### Add New EC2 Instance
Add to `ec2.tf` and update `terraform.tfvars` as needed

### View Current State
```bash
terraform state list
terraform state show aws_db_instance.mysql
```

### Destroy All Resources
```bash
terraform destroy
```

## 🐛 Troubleshooting

**Error: "Password validation failed"**
- Ensure password is at least 8 characters

**Error: "Invalid CIDR block"**
- Verify CIDR format: `x.x.x.x/x`
- Example: `192.168.1.0/24`

**Error: "AMI not found"**
- Verify `ami_owner_id` and `ami_name_pattern` match current region

## 📞 Support

For issues or questions:
1. Check `.gitignore` is properly configured
2. Verify `terraform.tfvars` has all required values
3. Run `terraform validate` to catch configuration errors

---

**Last Updated:** 2026-06-18
**Terraform Version:** >= 1.0
**AWS Provider:** >= 5.0
