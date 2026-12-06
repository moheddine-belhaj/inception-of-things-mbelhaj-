# Bonus — Local GitLab with K3d and Argo CD

Same setup as Part 3, but the Git repo lives in a **local GitLab** running inside the cluster instead of GitHub. Argo CD watches the GitLab project and deploys `wil42/playground` into `dev`. Changing the image tag in GitLab (`v1` → `v2`) updates the running app.

Runs in the project VM (`iot-host`), without Vagrant.

```mermaid
flowchart LR
  YOU["git push v2"] -->|port-forward :8181| GL["GitLab CE<br/>ns: gitlab<br/>root/iot-app"]
  GL -->|in-cluster URL| ARGO["Argo CD<br/>ns: argocd"]
  ARGO -->|syncs| APP["wil-playground<br/>ns: dev"]
  APP -->|LoadBalancer :8888| CURL["curl localhost:8888"]
```

## What was done

| Subject requirement | Solution |
|---|---|
| Latest GitLab from the official source | Official Helm chart `gitlab/gitlab` (CE), installed with Helm |
| GitLab runs locally | Inside the k3d cluster |
| Dedicated namespace `gitlab` | Created by `cluster.sh` |
| GitLab works with the cluster | Argo CD pulls from `http://gitlab-webservice-default.gitlab.svc:8181/root/iot-app.git` |
| Part 3 works with local GitLab | Same app, namespace `dev`, same v1 → v2 update flow |

To keep GitLab light, the Helm values disable what the bonus does not need: Runner, Registry, Prometheus, Ingress, cert-manager, KAS. GitLab is reached with `port-forward`, not Ingress/DNS.

## Structure

```
bonus/
├── scripts/
│   ├── install.sh       # Docker, kubectl, k3d, Helm
│   ├── cluster.sh       # k3d cluster "iot" + namespaces argocd, dev, gitlab
│   ├── gitlab.sh        # GitLab CE via Helm, prints root password
│   ├── gitlab-repo.sh   # pushes confs/app (v1) to new project root/iot-app
│   ├── argocd.sh        # Argo CD + GitLab repo credentials + Application
│   └── run.sh           # runs all of the above in order
└── confs/
    ├── gitlab-values.yaml   # minimal GitLab Helm values
    ├── application.yaml     # Argo CD Application → local GitLab repo
    └── app/
        ├── deployment.yaml  # wil42/playground:v1, namespace dev
        └── service.yaml     # LoadBalancer on port 8888
```

## Requirements

- Part 3 cluster removed (same name and port): `k3d cluster delete iot`
- ~6 GB free RAM in the VM for GitLab

## Run

Inside the VM, from the `bonus` folder:

```bash
./scripts/run.sh
```

GitLab takes **15–20 min** to start the first time. At the end the script prints the **GitLab root password** and the **Argo CD admin password**.

## Check

```bash
source ~/.bashrc
k get ns
k get pods -n gitlab
k get pods -n dev
curl http://localhost:8888/
```

Expected: namespaces `argocd`, `dev`, `gitlab`; GitLab pods `Running`; `{"status":"ok", "message": "v1"}`.

## UIs (open in the 42 PC browser)

The host VM forwards ports 8080 and 8181 to the PC. Inside the VM:

```bash
k -n gitlab port-forward --address 0.0.0.0 svc/gitlab-webservice-default 8181:8181
k -n argocd port-forward --address 0.0.0.0 svc/argocd-server 8080:443
```

| UI | URL | Login |
|---|---|---|
| GitLab | `http://localhost:8181` | `root` / GitLab root password |
| Argo CD | `https://localhost:8080` | `admin` / Argo CD password |

Passwords again if needed:

```bash
k -n gitlab get secret gitlab-gitlab-initial-root-password -o jsonpath='{.data.password}' | base64 -d; echo
k -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d; echo
```

## Update v1 → v2 (from local GitLab)

Keep the GitLab port-forward running, then in another terminal in the VM:

```bash
PASS=$(k -n gitlab get secret gitlab-gitlab-initial-root-password -o jsonpath='{.data.password}' | base64 -d)
git clone "http://root:${PASS}@localhost:8181/root/iot-app.git" ~/iot-app
cd ~/iot-app
sed -i 's/playground:v1/playground:v2/' deployment.yaml
git -c user.name=root -c user.email=root@localhost commit -am "v2"
git push
```

Click **Refresh** in Argo CD (or wait up to 3 min), then:

```bash
curl http://localhost:8888/
```

Expected: `{"status":"ok", "message": "v2"}`.

## Reset

```bash
k3d cluster delete iot
```

## Troubleshooting

| Problem | Fix |
|---|---|
| `gitlab.sh` times out | GitLab still starting: `k get pods -n gitlab -w`, rerun `./scripts/gitlab.sh` |
| GitLab pods `Pending` / `OOMKilled` | Not enough RAM: raise host VM memory (`vb.memory`) and `vagrant reload` |
| Helm error about an unknown value | Chart options changed: adjust `confs/gitlab-values.yaml` |
| `gitlab-repo.sh` push fails | Webservice not ready yet: wait, rerun `./scripts/gitlab-repo.sh` |
| Argo CD app `Unknown` / repo error | Check the repo secret: `k -n argocd get secret gitlab-repo` |
| `permission denied ... docker.sock` | `newgrp docker` (or log out/in) |