#!/bin/bash
# Install Argo CD and register the dev application from GitHub
set -e
DIR=$(dirname "$0")
kubectl apply -n argocd --server-side --force-conflicts \
  -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
kubectl wait -n argocd --for=condition=available deployment --all --timeout=300s
kubectl apply -f "$DIR/../confs/application.yaml"
echo -n "Argo CD admin password: "
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d; echo