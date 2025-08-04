#!/bin/bash

# Instance Initialization Script
set -e

echo "Initializing Convex instance..."

# Update system
echo "Updating system packages..."
sudo apt-get update
sudo apt-get upgrade -y

# Install Docker
echo "Installing Docker..."
sudo apt-get install -y docker.io docker-compose
sudo usermod -aG docker $USER
sudo systemctl start docker
sudo systemctl enable docker

# Install nginx
echo "Installing nginx..."
sudo apt-get install -y nginx

# Install PostgreSQL client (for testing)
echo "Installing PostgreSQL client..."
sudo apt-get install -y postgresql-client

# Create working directory
echo "Creating working directory..."
mkdir -p ~/convex
cd ~/convex

# Download configuration files
echo "Downloading configuration files..."
if [ -d "convex-gce-cloudsql-guide" ]; then
    cd convex-gce-cloudsql-guide
    git pull
else
    git clone https://github.com/YOUR_USERNAME/convex-gce-cloudsql-guide.git
    cd convex-gce-cloudsql-guide
fi

# Copy nginx configuration
echo "Configuring nginx..."
sudo cp nginx/convex.conf /etc/nginx/sites-available/convex
sudo ln -sf /etc/nginx/sites-available/convex /etc/nginx/sites-enabled/convex
sudo rm -f /etc/nginx/sites-enabled/default

# Test and restart nginx
sudo nginx -t
sudo systemctl restart nginx

echo ""
echo "Instance initialization complete!"
echo ""
echo "Next steps:"
echo "1. Copy .env.example to .env and configure:"
echo "   cp .env.example .env"
echo "   nano .env"
echo ""
echo "2. Start Convex:"
echo "   sudo docker-compose up -d"
echo ""
echo "3. Generate admin key:"
echo "   ./scripts/generate-admin-key.sh"