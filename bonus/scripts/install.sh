#!/bin/bash
# Install Docker, kubectl, k3d and Helm
set -e
sudo apt-get update
sudo apt-get install -y docker.io curl git
sudo usermod -aG docker "$USER"

KVER=$(curl -sSfL https://dl.k8s.io/release/stable.txt)
curl -sSfLo /tmp/kubectl "https://dl.k8s.io/release/$KVER/bin/linux/amd64/kubectl"
sudo install -m 755 /tmp/kubectl /usr/local/bin/kubectl

curl -sSfL https://raw.githubusercontent.com/k3d-io/k3d/main/install.sh | bash
curl -sSfL https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash

grep -q 'alias k=' ~/.bashrc || echo 'alias k=kubectl' >> ~/.bashrc