#!/bin/bash
# runs once when the server is first created; log: /var/log/cloud-init-output.log
set -eux

# swap, because 2 GB of RAM is not enough for Docker builds
fallocate -l 4G /swapfile
chmod 600 /swapfile
mkswap /swapfile
swapon /swapfile
echo '/swapfile none swap sw 0 0' >> /etc/fstab

apt-get update
apt-get install -y docker.io docker-buildx git

git clone ${repo_url} /opt/app
docker build -t my-jenkins /opt/app/jenkins
docker run -d --name jenkins --restart unless-stopped -p 8080:8080 \
  -v jenkins_home:/var/jenkins_home \
  -v /var/run/docker.sock:/var/run/docker.sock \
  --group-add "$(stat -c %g /var/run/docker.sock)" \
  my-jenkins
