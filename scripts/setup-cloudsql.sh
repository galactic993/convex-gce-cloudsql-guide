#!/bin/bash

# Cloud SQL Setup Script for Convex
set -e

echo "Setting up Cloud SQL for Convex..."

# Configuration
PROJECT_ID=${1:-$(gcloud config get-value project)}
INSTANCE_NAME=${2:-convex-postgres}
REGION=${3:-asia-northeast1}
ZONE=${4:-asia-northeast1-a}
DB_NAME=${5:-convex_self_hosted}
DB_USER=${6:-convex_user}

if [ -z "$PROJECT_ID" ]; then
    echo "Error: Project ID not set. Please run 'gcloud config set project YOUR_PROJECT_ID' or pass it as first argument"
    exit 1
fi

echo "Configuration:"
echo "  Project ID: $PROJECT_ID"
echo "  Instance Name: $INSTANCE_NAME"
echo "  Region: $REGION"
echo "  Database: $DB_NAME"
echo "  User: $DB_USER"
echo ""

# Create Cloud SQL instance
echo "Creating Cloud SQL instance..."
gcloud sql instances create $INSTANCE_NAME \
    --database-version=POSTGRES_15 \
    --cpu=2 \
    --memory=4GB \
    --zone=$ZONE \
    --network=default \
    --no-assign-ip \
    --project=$PROJECT_ID

# Create database
echo "Creating database..."
gcloud sql databases create $DB_NAME \
    --instance=$INSTANCE_NAME \
    --project=$PROJECT_ID

# Generate secure password
DB_PASSWORD=$(openssl rand -base64 32)
echo "Generated password for $DB_USER: $DB_PASSWORD"
echo "IMPORTANT: Save this password securely!"

# Create user
echo "Creating database user..."
gcloud sql users create $DB_USER \
    --instance=$INSTANCE_NAME \
    --password="$DB_PASSWORD" \
    --project=$PROJECT_ID

# Get connection name
CONNECTION_NAME=$(gcloud sql instances describe $INSTANCE_NAME --format="value(connectionName)" --project=$PROJECT_ID)

echo ""
echo "Cloud SQL setup complete!"
echo ""
echo "Connection details:"
echo "  Connection Name: $CONNECTION_NAME"
echo "  Database: $DB_NAME"
echo "  User: $DB_USER"
echo "  Password: $DB_PASSWORD"
echo ""
echo "Add these to your .env file:"
echo "  CLOUD_SQL_CONNECTION_NAME=$CONNECTION_NAME"
echo "  POSTGRES_URL=postgresql://$DB_USER:$(echo -n $DB_PASSWORD | jq -sRr @uri)@host.docker.internal:5432"