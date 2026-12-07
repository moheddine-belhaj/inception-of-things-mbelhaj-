#!/bin/bash
# Wait for the node to be Ready, then deploy the three apps and the Ingress
set -e
KUBECTL=/usr/local/bin/kubectl
until $KUBECTL get nodes 2>/dev/null | grep -q ' Ready'; do sleep 5; done
$KUBECTL apply -f /tmp/confs