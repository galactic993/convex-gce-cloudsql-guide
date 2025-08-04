#!/bin/bash

# Generate Admin Key Script
set -e

echo "Generating Convex admin key..."

# Check if backend container is running
if ! sudo docker ps | grep -q backend; then
    echo "Error: Backend container is not running!"
    echo "Please start the services first: sudo docker-compose up -d"
    exit 1
fi

# Get container name
CONTAINER_NAME=$(sudo docker ps --format "table {{.Names}}" | grep backend | head -1)

if [ -z "$CONTAINER_NAME" ]; then
    echo "Error: Could not find backend container!"
    exit 1
fi

echo "Using container: $CONTAINER_NAME"

# Generate admin key
ADMIN_KEY=$(sudo docker exec $CONTAINER_NAME ./generate_admin_key.sh | grep "convex-self-hosted" | tail -1)

if [ -z "$ADMIN_KEY" ]; then
    echo "Error: Failed to generate admin key!"
    exit 1
fi

echo ""
echo "Admin key generated successfully!"
echo ""
echo "Admin Key: $ADMIN_KEY"
echo ""
echo "Add this to your project's .env.local file:"
echo "CONVEX_SELF_HOSTED_URL='http://YOUR_INSTANCE_IP:3210'"
echo "CONVEX_SELF_HOSTED_ADMIN_KEY='$ADMIN_KEY'"