#!/bin/bash
# Prepares an Amazon Linux 2023 instance: Docker, Node.js and Jenkins.
# Usage on the server: sudo bash setup-server.sh
set -euo pipefail

# Small instances need swap for Jenkins plus a Docker build
if [ ! -f /swapfile ]; then
  dd if=/dev/zero of=/swapfile bs=1M count=2048 status=none
  chmod 600 /swapfile
  mkswap /swapfile >/dev/null
  swapon /swapfile
  echo '/swapfile none swap sw 0 0' >> /etc/fstab
fi

# Jenkins takes its node offline when /tmp has under 1 GB free
mkdir -p /etc/systemd/system/tmp.mount.d
printf '[Mount]\nOptions=mode=1777,strictatime,nosuid,nodev,size=2G\n' > /etc/systemd/system/tmp.mount.d/size.conf
mount -o remount,size=2G /tmp

# Jenkins LTS repository (https://www.jenkins.io/doc/book/installing/linux/)
curl -fsSL -o /etc/yum.repos.d/jenkins.repo https://pkg.jenkins.io/rpm-stable/jenkins.repo
rpm --import https://pkg.jenkins.io/rpm-stable/jenkins.io-2026.key

dnf install -y docker git fontconfig java-21-amazon-corretto nodejs24 nodejs24-npm jenkins

# Let the pipeline use Docker
usermod -aG docker jenkins

systemctl daemon-reload
systemctl enable --now docker jenkins

docker --version
node --version
systemctl is-active docker jenkins
