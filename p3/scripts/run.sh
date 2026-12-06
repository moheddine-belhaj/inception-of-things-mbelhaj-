#!/bin/bash
# Install the tools, create the k3d cluster and deploy Argo CD in one run
set -e
DIR=$(cd "$(dirname "$0")" && pwd)

"$DIR/install.sh"
sg docker -c "$DIR/cluster.sh && $DIR/argocd.sh"