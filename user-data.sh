#!/bin/bash
set -e

# Update package index and install Docker
apt-get update -y
apt-get install -y docker.io

# Enable and start Docker
systemctl enable docker
systemctl start docker
usermod -aG docker ubuntu
docker --version



# Install jenkins on ubuntu

#!/bin/bash
set -e

export DEBIAN_FRONTEND=noninteractive

# # Update package index and install prerequisites (Java 21 + curl)
# apt-get update -y
# apt-get install -y fontconfig openjdk-21-jre curl ca-certificates

# Add the official Jenkins LTS GPG key and repository
# mkdir -p /usr/share/keyrings
# curl -fsSL https://pkg.jenkins.io/debian-stable/jenkins.io-2026.key -o /usr/share/keyrings/jenkins-keyring.asc
# chmod 644 /usr/share/keyrings/jenkins-keyring.asc
# echo "deb [signed-by=/usr/share/keyrings/jenkins-keyring.asc] https://pkg.jenkins.io/debian-stable binary/" > /etc/apt/sources.list.d/jenkins.list

# # Install Jenkins
# apt-get update -y
# apt-get install -y jenkins

# # Enable and start Jenkins
# systemctl enable jenkins
# systemctl start jenkins

# Installing AWS CLI
apt-get install -y unzip
curl -fsSL "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o /tmp/awscliv2.zip
unzip -q -o /tmp/awscliv2.zip -d /tmp
/tmp/aws/install --update
rm -rf /tmp/aws /tmp/awscliv2.zip
aws --version
