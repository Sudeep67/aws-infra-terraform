#!/bin/bash
set -e

echo "==> Bootstrapping ${project_name} server"

# Update system
yum update -y

# Install Docker
yum install -y docker
systemctl enable docker
systemctl start docker
usermod -aG docker ec2-user

# Install Docker Compose
curl -SL https://github.com/docker/compose/releases/latest/download/docker-compose-linux-x86_64 \
  -o /usr/local/bin/docker-compose
chmod +x /usr/local/bin/docker-compose

# Install useful tools
yum install -y git curl htop

echo "==> Bootstrap complete for ${project_name}"
