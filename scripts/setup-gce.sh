#!/bin/bash

# GCE Setup Script for Convex
set -e

echo "Setting up GCE instance for Convex..."

# Configuration
INSTANCE_NAME=${1:-convex-backend}
ZONE=${2:-asia-northeast1-a}
MACHINE_TYPE=${3:-e2-standard-2}  # 8GB RAM for development
ENVIRONMENT=${4:-development}

echo "Configuration:"
echo "  Instance Name: $INSTANCE_NAME"
echo "  Zone: $ZONE"
echo "  Machine Type: $MACHINE_TYPE"
echo "  Environment: $ENVIRONMENT"
echo ""

# Create GCE instance
echo "Creating GCE instance..."
gcloud compute instances create $INSTANCE_NAME \
    --zone=$ZONE \
    --machine-type=$MACHINE_TYPE \
    --image-family=ubuntu-2204-lts \
    --image-project=ubuntu-os-cloud \
    --boot-disk-size=50GB \
    --tags=convex-server

# Create firewall rules
echo "Creating firewall rules..."
gcloud compute firewall-rules create allow-convex-ports-$ENVIRONMENT \
    --allow tcp:3210,tcp:3211,tcp:6791,tcp:80,tcp:443,tcp:8080 \
    --source-ranges 0.0.0.0/0 \
    --target-tags convex-server \
    --description="Allow Convex ports for $ENVIRONMENT"

# Get instance IP
INSTANCE_IP=$(gcloud compute instances describe $INSTANCE_NAME --zone=$ZONE --format='get(networkInterfaces[0].accessConfigs[0].natIP)')

echo ""
echo "GCE instance created successfully!"
echo "Instance IP: $INSTANCE_IP"
echo ""
echo "Next steps:"
echo "1. SSH into the instance:"
echo "   gcloud compute ssh $INSTANCE_NAME --zone=$ZONE"
echo ""
echo "2. Run the initialization script:"
echo "   curl -sSL https://raw.githubusercontent.com/YOUR_USERNAME/convex-gce-cloudsql-guide/main/scripts/init-instance.sh | bash"