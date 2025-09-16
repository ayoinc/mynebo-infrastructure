# MyNebo Infrastructure

🏗️ **Complete AWS infrastructure for MyNebo social media platform using Terraform**

## 🚀 Quick Start

```bash
# Clone the repository
git clone https://github.com/mynebo-hq/mynebo-infrastructure.git
cd mynebo-infrastructure

# Configure your variables
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your settings

# Deploy infrastructure
./deploy.sh
```

## 📁 Repository Structure

```
mynebo-infrastructure/
├── modules/                 # Terraform modules
│   ├── networking/         # VPC, subnets, security groups
│   ├── certificates/       # SSL certificates (ACM)
│   ├── database/          # RDS PostgreSQL
│   ├── backend/           # Elastic Beanstalk
│   ├── frontend/          # S3 + CloudFront
│   ├── storage/           # S3 deployment bucket
│   └── monitoring/        # CloudWatch, alarms
├── main.tf                # Main configuration
├── variables.tf           # Input variables
├── outputs.tf             # Output values
├── terraform.tfvars.example # Example configuration
├── deploy.sh              # Deployment script
├── destroy.sh             # Cleanup script
└── README.md              # This file
```

## 🏗️ Architecture

- **Frontend**: S3 + CloudFront CDN with SSL
- **Backend**: Elastic Beanstalk with auto-scaling
- **Database**: RDS PostgreSQL with encryption
- **Networking**: VPC with public/private subnets
- **Security**: SSL certificates, security groups, IAM roles
- **Monitoring**: CloudWatch dashboards and alarms

## 🔧 Configuration

### Required Variables

```hcl
# terraform.tfvars
aws_region   = "us-east-1"
project_name = "mynebo"
environment  = "production"
db_password  = "your-secure-password"
jwt_secret   = "your-jwt-secret"

# Optional: Custom domain
# domain_name = "mynebo.com"
```

## 📊 What Gets Created

- **28+ AWS Resources** including:
  - VPC with public/private subnets
  - RDS PostgreSQL database
  - Elastic Beanstalk application
  - S3 buckets for frontend and deployments
  - CloudFront distribution
  - SSL certificates (if domain provided)
  - CloudWatch monitoring and alarms

## 💰 Cost Estimate

- **Production**: ~$71/month
- **Development**: ~$25/month (without NAT gateways)

## 🚀 Deployment

```bash
# Full deployment
./deploy.sh

# Manual steps
terraform init
terraform plan
terraform apply
```

## 🧹 Cleanup

```bash
./destroy.sh
```

## 🔗 Related Repositories

- **Frontend**: [mynebo-frontend](https://github.com/mynebo-hq/mynebo-frontend)
- **Backend**: [mynebo-backend](https://github.com/mynebo-hq/mynebo-backend)

## 📞 Support

For issues and questions, please open a GitHub issue.