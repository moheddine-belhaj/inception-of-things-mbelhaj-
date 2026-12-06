# Part 3 — K3d and Argo CD

A K3d cluster (K3s inside Docker) where **Argo CD** deploys `wil42/playground` from this public GitHub repo. Changing the image tag in Git (`v1` → `v2`) updates the running app automatically.

Runs in the project VM (`iot-host`), **without Vagrant**.

```mermaid
flowchart LR
  GH["GitHub repo<br/>p3/confs/app/deployment.yaml"] -->|watched by| ARGO["Argo CD<br/>namespace: argocd"]
  ARGO -->|syncs| APP["wil-playground<br/>namespace: dev"]
  APP -->|LoadBalancer :8888| CURL["curl localhost:8888"]
```

## K3s vs K3d

| | K3s | K3d |
|---|---|---|
| What | Lightweight Kubernetes distribution | Tool that runs K3s **inside Docker containers** |
| Nodes | Real machines / VMs (p1, p2) | Docker containers |
| Needs | A Linux host | Docker |
| Use | Edge, small clusters, VMs | Fast local clusters, CI, testing |

## Structure

```
p3/
├── scripts/
│   ├── install.sh      # Docker, kubectl, k3d
│   ├── cluster.sh      # k3d cluster "iot" + namespaces argocd, dev
│   └── argocd.sh       # Argo CD + Application, prints admin password
└── confs/
    ├── application.yaml   # Argo CD Application → this repo, path p3/confs/app
    └── app/
        ├── deployment.yaml   # wil42/playground:v1, namespace dev
        └── service.yaml      # LoadBalancer on port 8888
```

| Item | Value |
|---|---|
| Repo watched by Argo CD | `https://github.com/moheddine-belhaj/inception-of-things-mbelhaj-` |
| Path | `p3/confs/app` |
| App | `wil42/playground` (`v1` / `v2`), port `8888` |
| Sync | Automated, prune + self-heal |

## Run

Inside the VM, from the `p3` folder:

```bash
cd ~/p3
./scripts/run.sh
```

`argocd.sh` prints the Argo CD **admin password** at the end.

## Check

```bash
source ~/.bashrc
k get ns
k get pods -n dev
curl http://localhost:8888/
```

Expected:

```
argocd   Active
dev      Active
wil-playground-xxxxx   1/1   Running
{"status":"ok", "message": "v1"}
```

## Argo CD UI

```bash
k port-forward svc/argocd-server -n argocd 8080:443
```

Open `https://localhost:8080` → login `admin` / password from `argocd.sh`. The app `wil-playground` shows **Synced** / **Healthy**.

## Update v1 → v2

On the machine where the repo is cloned:

```bash
sed -i 's/wil42\/playground:v1/wil42\/playground:v2/' p3/confs/app/deployment.yaml
git add p3/confs/app/deployment.yaml && git commit -m "v2" && git push
```

Wait up to 3 min (or click **Refresh** in Argo CD), then in the VM:

```bash
k get pods -n dev
curl http://localhost:8888/
```

Expected: `{"status":"ok", "message": "v2"}`. Swap `v2`/`v1` in the `sed` to go back.

## Reset

```bash
k3d cluster delete iot
```

## Troubleshooting

| Problem | Fix |
|---|---|
| `permission denied ... docker.sock` | Run `newgrp docker` (or log out/in) after `install.sh` |
| No pod in `dev` | Wait ~1 min for first sync; check `k get applications -n argocd` |
| `curl localhost:8888` refused | Pod not ready yet: `k get pods -n dev` |
| App stays on old version | Check the push reached GitHub, then **Refresh** in Argo CD |
| `cluster.sh`: namespace already exists | Cluster already created: `k3d cluster delete iot` and rerun |