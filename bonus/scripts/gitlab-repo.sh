#!/bin/bash
# Push the app manifests (v1) to a new GitLab project root/iot-app
set -e
DIR=$(cd "$(dirname "$0")" && pwd)
PASS=$(kubectl -n gitlab get secret gitlab-gitlab-initial-root-password -o jsonpath='{.data.password}' | base64 -d)

kubectl -n gitlab port-forward svc/gitlab-webservice-default 8181:8181 >/dev/null 2>&1 &
PF=$!
trap 'kill $PF' EXIT
sleep 5

TMP=$(mktemp -d)
cp "$DIR/../confs/app/"*.yaml "$TMP/"
cd "$TMP"
git init -q -b main
git add .
git -c user.name=root -c user.email=root@localhost commit -qm "v1"
git push -q "http://root:${PASS}@localhost:8181/root/iot-app.git" main
echo "Pushed manifests to root/iot-app"