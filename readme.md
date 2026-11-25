# Inception-of-Things (IoT)

> A System Administration project (42 Heilbronn)  a hands-on, minimal introduction to **Kubernetes** using **K3s**, **K3d**, **Vagrant** and **Argo CD**.

---

##  Description

**Inception-of-Things** is the follow-up to *Born2beRoot* and *Inception*. Instead of Docker Compose, you build and operate real Kubernetes clusters, step by step:

1. Provision virtual machines with **Vagrant** and run a **K3s** cluster on them.
2. Deploy several web applications on K3s and route traffic to them with an **Ingress**.
3. Use **K3d** (K3s inside Docker) and **Argo CD** to build a **continuous deployment** pipeline driven by a GitHub repository.
4. *(Bonus)* Add a local **GitLab** instance to the cluster.

The whole project must be done inside a **virtual machine**.

>  Kubernetes is far too large to master in one subject  this project is a deliberately minimal introduction.

---

##  Goal

- Understand how a lightweight Kubernetes cluster is created, configured and operated.
- Learn the difference between **K3s** (lightweight Kubernetes distribution) and **K3d** (runs K3s nodes as Docker containers).
- Expose several applications behind a single IP using host-based **Ingress** routing.
- Set up a **GitOps** workflow: change a file in Git → the cluster updates itself automatically.

---

##  Requirements

### General guidelines
- Everything runs in a **virtual machine**.
- All config files live in folders at the repo root: `p1`, `p2`, `p3` (and `bonus`).
- Scripts go in a `scripts/` folder, configuration files in a `confs/` folder.
- Use any tool/provider you want for the host VM and for Vagrant.

### Part 1 : K3s and Vagrant (`p1`)
- Write a `Vagrantfile` (modern practices) using the latest stable version of a distribution of your choice, with minimal resources (**1 CPU, 512–1024 MB RAM**).
- Box must come from a distribution-published image or one you build yourself (e.g. Packer) via `config.vm.box_url`.
- Two machines, named after a team member's login:
  | Machine | Hostname | IP | K3s mode |
  |---|---|---|---|
  | Server | `<login>S` | `192.168.56.110` | controller |
  | ServerWorker | `<login>SW` | `192.168.56.111` | agent |
- Dedicated IP on a dedicated network interface.
- Passwordless **SSH** to both machines.
- Install `kubectl` and verify with `kubectl get nodes -o wide`.

### Part 2 : K3s and three simple applications (`p2`)
- One VM (`<login>S`) running K3s in **server** mode, reachable at `192.168.56.110`.
- Deploy **3 web apps** with an **Ingress**:
  - `Host: app1.com` → **app1**
  - `Host: app2.com` → **app2** (**3 replicas**)
  - anything else → **app3** (default)

### Part 3 : K3d and Argo CD (`p3`)
- No Vagrant this time: install **K3d** (and Docker) on the VM, with a **script** that installs all required tools.
- Create two namespaces:
  - `argocd`  dedicated to Argo CD
  - `dev`  contains the application, deployed automatically by Argo CD
- Public **GitHub repository** (must contain a team member's login in its name) holding the manifests.
- The app must have **two versions** (`v1` and `v2`) available on Docker Hub  either Wil's app (`wil42/playground`, port `8888`) or your own public image.
- Prove it works: change the version tag in GitHub → Argo CD syncs → the app serves the new version.

###  Bonus : GitLab (`bonus`)
- Run the latest **GitLab** locally, in a dedicated `gitlab` namespace (Helm is allowed).
- Integrate it with the cluster so that everything from Part 3 works with your local GitLab.
- Only evaluated if the mandatory part is **flawless**.

### Expected repository structure
```
.
├── p1/
│   ├── Vagrantfile
│   ├── scripts/
│   └── confs/
├── p2/
│   ├── Vagrantfile
│   ├── scripts/
│   └── confs/
├── p3/
│   ├── scripts/
│   └── confs/
└── bonus/
    ├── scripts/
    └── confs/
```

---

##  What We Learn

- Virtual machine provisioning and **Infrastructure as Code** with Vagrant
- Kubernetes fundamentals: nodes, pods, deployments, replicas, services, namespaces
- Cluster architecture: **controller (server)** vs **agent (worker)** nodes
- **Ingress** and host-based routing (Traefik with K3s)
- K3s vs K3d, and running Kubernetes inside Docker
- Docker image **tagging** and publishing to Docker Hub
- **Continuous Deployment** and **GitOps** with Argo CD
- Automating setup with shell scripts
- Reading documentation and debugging real infrastructure
- *(Bonus)* Deploying and configuring a self-hosted GitLab with Helm

---

##  Technologies Used

| Tool | Purpose |
|---|---|
| **Vagrant** | Reproducible VM provisioning |
| **VirtualBox** (or other provider) | Virtualization backend |
| **K3s** | Lightweight Kubernetes distribution |
| **K3d** | K3s clusters running in Docker |
| **Docker / Docker Hub** | Containers and image registry |
| **kubectl** | Kubernetes CLI |
| **Argo CD** | GitOps continuous deployment |
| **Ingress (Traefik)** | HTTP routing to applications |
| **GitHub** | Source of truth for manifests |
| **Shell scripts** | Automated installation |
| **GitLab + Helm** | *(Bonus)* Local Git hosting and package management |

---

##  Resources

- Subject: [docs/inception-of-things.pdf](docs/inception-of-things.pdf)
