#!/bin/bash
# Install Argo CD, give it access to the GitLab repo and register the dev application
set -e
DIR=$(cd "$(dirname "$0")" && pwd)
PASS=$(kubectl -n gitlab get secret gitlab-gitlab-initial-root-password -o jsonpath='{.data.password}' | base64 -d)

kubectl apply -n argocd --server-side --force-conflicts \
  -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
kubectl wait -n argocd --for=condition=available deployment --all --timeout=300s

kubectl -n argocd create secret generic gitlab-repo \
  --from-literal=type=git \
  --from-literal=url=http://gitlab-webservice-default.gitlab.svc:8181/root/iot-app.git \
  --from-literal=username=root --from-literal=password="$PASS" \
  --dry-run=client -o yaml \
  | kubectl label -f - --local -o yaml argocd.argoproj.io/secret-type=repository \
  | kubectl apply -f -

kubectl apply -f "$DIR/../confs/application.yaml"
echo -n "Argo CD admin password: "
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d; echo