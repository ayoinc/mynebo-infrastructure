#!/bin/bash

echo "🚀 MyNebo Quick Deploy"
echo "======================"

# Check if backend zip exists, create if not
if [ ! -f "../mynebo-backend-ssl.zip" ]; then
    echo "📦 Creating backend package..."
    cd ../backend
    zip -r ../mynebo-backend-ssl.zip . -x "node_modules/*" ".git/*"
    cd ../terraform
fi

# Deploy infrastructure
echo "🏗️  Deploying infrastructure..."
terraform apply -auto-approve

# Get outputs
echo "📊 Getting deployment URLs..."
echo ""
echo "✅ DEPLOYMENT COMPLETE!"
echo "========================"
terraform output

echo ""
echo "🎨 To deploy frontend:"
echo "1. cd .."
echo "2. npm run build"
echo "3. aws s3 sync out/ s3://\$(terraform output -raw s3_frontend_bucket) --delete"
echo ""