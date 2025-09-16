#!/bin/bash

echo "🚀 MyNebo Complete Infrastructure Deployment"
echo "============================================"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Check prerequisites
echo -e "${BLUE}🔍 Checking prerequisites...${NC}"

if ! command -v terraform &> /dev/null; then
    echo -e "${RED}❌ Terraform not found. Please install Terraform.${NC}"
    exit 1
fi

if ! command -v aws &> /dev/null; then
    echo -e "${RED}❌ AWS CLI not found. Please install AWS CLI.${NC}"
    exit 1
fi

# Check AWS credentials
if ! aws sts get-caller-identity &> /dev/null; then
    echo -e "${RED}❌ AWS credentials not configured. Please run 'aws configure'.${NC}"
    exit 1
fi

echo -e "${GREEN}✅ Prerequisites check passed${NC}"

# Create backend package if it doesn't exist
if [ ! -f "../mynebo-backend-ssl.zip" ]; then
    echo -e "${YELLOW}📦 Creating backend package...${NC}"
    cd ../backend
    if [ ! -d "node_modules" ]; then
        echo -e "${YELLOW}📦 Installing backend dependencies...${NC}"
        npm install
    fi
    zip -r ../mynebo-backend-ssl.zip . -x "node_modules/*" ".git/*" "*.log"
    cd ../terraform
    echo -e "${GREEN}✅ Backend package created${NC}"
fi

# Initialize Terraform
echo -e "${BLUE}🏗️  Initializing Terraform...${NC}"
terraform init

# Validate configuration
echo -e "${BLUE}🔍 Validating Terraform configuration...${NC}"
terraform validate
if [ $? -ne 0 ]; then
    echo -e "${RED}❌ Terraform validation failed${NC}"
    exit 1
fi

# Plan deployment
echo -e "${BLUE}📋 Planning deployment...${NC}"
terraform plan -out=tfplan

# Confirm deployment
echo -e "${YELLOW}⚠️  This will create AWS resources that may incur charges.${NC}"
read -p "Do you want to proceed with deployment? (y/N): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo -e "${YELLOW}🛑 Deployment cancelled${NC}"
    exit 0
fi

# Apply deployment
echo -e "${BLUE}🔨 Deploying complete infrastructure...${NC}"
terraform apply tfplan

if [ $? -ne 0 ]; then
    echo -e "${RED}❌ Terraform deployment failed${NC}"
    exit 1
fi

# Get outputs
echo -e "${BLUE}📊 Getting deployment information...${NC}"
BACKEND_URL=$(terraform output -raw backend_url 2>/dev/null)
FRONTEND_BUCKET=$(terraform output -raw s3_frontend_bucket 2>/dev/null)
CLOUDFRONT_URL=$(terraform output -raw frontend_url 2>/dev/null)
DISTRIBUTION_ID=$(terraform output -raw cloudfront_distribution_id 2>/dev/null)
DASHBOARD_URL=$(terraform output -raw monitoring_dashboard_url 2>/dev/null)
SSL_CERT_ARN=$(terraform output -raw ssl_certificate_arn 2>/dev/null)

echo ""
echo -e "${GREEN}✅ INFRASTRUCTURE DEPLOYED SUCCESSFULLY!${NC}"
echo "================================================"
echo -e "${BLUE}🔧 Backend API:${NC} $BACKEND_URL"
echo -e "${BLUE}🌐 Frontend URL:${NC} $CLOUDFRONT_URL"
echo -e "${BLUE}📦 Frontend Bucket:${NC} $FRONTEND_BUCKET"
echo -e "${BLUE}📊 Dashboard:${NC} $DASHBOARD_URL"

if [ ! -z "$SSL_CERT_ARN" ]; then
    echo -e "${BLUE}🔒 SSL Certificate:${NC} $SSL_CERT_ARN"
    echo -e "${YELLOW}⚠️  Don't forget to validate your SSL certificate in ACM!${NC}"
fi

echo ""

# Build and deploy frontend
echo -e "${BLUE}🎨 Building and deploying frontend...${NC}"
cd ..

# Check if package.json exists
if [ ! -f "package.json" ]; then
    echo -e "${RED}❌ package.json not found. Please ensure you're in the correct directory.${NC}"
    exit 1
fi

# Install dependencies if needed
if [ ! -d "node_modules" ]; then
    echo -e "${YELLOW}📦 Installing frontend dependencies...${NC}"
    npm install
fi

# Build the frontend
echo -e "${BLUE}🔨 Building frontend...${NC}"
npm run build

if [ $? -ne 0 ]; then
    echo -e "${RED}❌ Frontend build failed${NC}"
    exit 1
fi

# Upload to S3
echo -e "${BLUE}📤 Uploading frontend files to S3...${NC}"
aws s3 sync out/ s3://$FRONTEND_BUCKET --delete --cache-control "public, max-age=31536000" --exclude "*.html" --exclude "service-worker.js"
aws s3 sync out/ s3://$FRONTEND_BUCKET --delete --cache-control "public, max-age=0, must-revalidate" --include "*.html" --include "service-worker.js"

# Invalidate CloudFront cache
echo -e "${BLUE}🔄 Invalidating CloudFront cache...${NC}"
aws cloudfront create-invalidation --distribution-id $DISTRIBUTION_ID --paths "/*" > /dev/null

echo ""
echo -e "${GREEN}🎉 COMPLETE DEPLOYMENT FINISHED!${NC}"
echo "================================="
echo -e "${GREEN}🌐 Frontend:${NC} $CLOUDFRONT_URL"
echo -e "${GREEN}🔧 Backend:${NC} $BACKEND_URL"
echo -e "${GREEN}📊 Monitoring:${NC} $DASHBOARD_URL"
echo ""
echo -e "${BLUE}📝 Next Steps:${NC}"
echo "1. Test your application at the frontend URL"
echo "2. Monitor your infrastructure via the dashboard"
echo "3. Set up DNS records if using a custom domain"
echo "4. Configure SSL certificate validation if needed"
echo ""

# Clean up
rm -f tfplan