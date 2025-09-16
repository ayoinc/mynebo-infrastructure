#!/bin/bash

echo "🗑️  MyNebo Infrastructure Cleanup"
echo "================================="

# Get bucket names before destroying
FRONTEND_BUCKET=$(terraform output -raw s3_frontend_bucket 2>/dev/null)
DEPLOYMENTS_BUCKET=$(terraform output -raw s3_deployments_bucket 2>/dev/null)

if [ ! -z "$FRONTEND_BUCKET" ]; then
    echo "🧹 Emptying frontend bucket: $FRONTEND_BUCKET"
    aws s3 rm s3://$FRONTEND_BUCKET --recursive
fi

if [ ! -z "$DEPLOYMENTS_BUCKET" ]; then
    echo "🧹 Emptying deployments bucket: $DEPLOYMENTS_BUCKET"
    aws s3 rm s3://$DEPLOYMENTS_BUCKET --recursive
fi

echo "💥 Destroying modular infrastructure..."
terraform destroy -auto-approve

echo "✅ Cleanup complete!"