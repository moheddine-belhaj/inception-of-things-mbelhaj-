#!/bin/bash
# Install Docker, kubectl and k3d
set -e
sudo apt-get update
sudo apt-get install -y docker.io curl
sudo usermod -aG docker "$USER"

KVER=$(curl -sSfL https://dl.k8s.io/release/stable.txt)
curl -sSfLo /tmp/kubectl "https://dl.k8s.io/release/$KVER/bin/linux/amd64/kubectl"
sudo install -m 755 /tmp/kubectl /usr/local/bin/kubectl

curl -sSfL https://raw.githubusercontent.com/k3d-io/k3d/main/install.sh | bash

grep -q 'alias k=' ~/.bashrc || echo 'alias k=kubectl' >> ~/.bashrc
echo "Done. Run: newgrp docker"