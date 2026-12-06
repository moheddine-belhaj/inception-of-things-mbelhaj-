#!/bin/bash
# Deploy GitLab CE (official all-in-one image) in namespace gitlab and wait until it is ready
set -e
DIR=$(cd "$(dirname "$0")" && pwd)
kubectl -n gitlab get secret gitlab-root >/dev/null 2>&1 || \
  kubectl -n gitlab create secret generic gitlab-root --from-literal=password="$(openssl rand -hex 16)Gx9"
kubectl apply -f "$DIR/../confs/gitlab.yaml"
kubectl -n gitlab rollout status deployment/gitlab --timeout=1800s
echo -n "GitLab root password: "
kubectl -n gitlab get secret gitlab-root -o jsonpath='{.data.password}' | base64 -d; echo