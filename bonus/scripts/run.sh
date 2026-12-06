#!/bin/bash
# Run the whole bonus setup in order
set -e
DIR=$(cd "$(dirname "$0")" && pwd)
"$DIR/install.sh"
sg docker -c "$DIR/cluster.sh && $DIR/gitlab.sh && $DIR/gitlab-repo.sh && $DIR/argocd.sh"