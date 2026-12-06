#!/bin/bash
# Create the k3d cluster without Traefik (unused) and the argocd, dev and gitlab namespaces
set -e
k3d cluster create iot -p "8888:8888@loadbalancer" --k3s-arg "--disable=traefik@server:0"
kubectl create namespace argocd
kubectl create namespace dev
kubectl create namespace gitlab