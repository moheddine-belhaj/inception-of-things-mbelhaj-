#!/bin/bash
# Create the k3d cluster and the argocd, dev and gitlab namespaces
set -e
k3d cluster create iot -p "8888:8888@loadbalancer"
kubectl create namespace argocd
kubectl create namespace dev
kubectl create namespace gitlab