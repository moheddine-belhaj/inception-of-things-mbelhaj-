#!/bin/bash
# Install the latest GitLab CE in namespace gitlab with the official Helm chart
set -e
DIR=$(cd "$(dirname "$0")" && pwd)
helm repo add gitlab https://charts.gitlab.io >/dev/null 2>&1 || true
helm repo update
helm upgrade --install gitlab gitlab/gitlab -n gitlab \
  -f "$DIR/../confs/gitlab-values.yaml" --timeout 1200s
kubectl -n gitlab wait --for=condition=available deployment/gitlab-webservice-default --timeout=1200s
echo -n "GitLab root password: "
kubectl -n gitlab get secret gitlab-gitlab-initial-root-password -o jsonpath='{.data.password}' | base64 -d; echo