# Part 1: K3s and Vagrant

Two virtual machines, created with Vagrant, form a small K3s cluster.

| Machine | Role | IP | CPU | RAM |
|---|---|---|---|---|
| `aguediriS` | K3s server (controller) | `192.168.56.110` | 1 | 2048 MB |
| `aguediriSW` | K3s agent (worker) | `192.168.56.111` | 1 | 1024 MB |

Both run Rocky Linux 10.3.

## Files

| File | Purpose |
|---|---|
| `Vagrantfile` | Defines the two machines, their IPs and the shared K3s token |
| `scripts/server.sh` | Installs K3s in server mode |
| `scripts/agent.sh` | Installs K3s in agent mode and joins the server |

## What we did

- Named the machines after the login `aguediri`, with the suffix `S` (server) and `SW` (server worker). The same name is used in Vagrant, as the hostname and in VirtualBox.
- Gave each machine a fixed IP on a private network.
- Passed one token (`aguediri-iot-p1-token`) to both scripts, so the worker can join without copying a file from the server.
- Bound K3s and its pod network (Flannel) to the private network interface, and kept the default route on the NAT interface for downloads.
- Disabled `firewalld` so the two nodes can reach each other.
- Disabled Traefik and metrics-server, which this part does not need, to save memory.
- Made the kubeconfig readable (`644`), so `kubectl` works without `sudo`.
- Disabled the default `/vagrant` shared folder.

## How to run

Run these commands inside the host VM (see [../host/README.md](../host/README.md)), where the project is copied to `~/IoT`.

```bash
cd ~/IoT/p1
vagrant up
```

The server is created first, then the worker. The first run also downloads the box.

## Check that it works

```bash
vagrant status
vagrant ssh aguediriS
vagrant ssh aguediriSW

kubectl get nodes -o wide
```

Both nodes should be `Ready`, with the IPs from the table above. Node names appear in lowercase (`aguediris`, `aguedirisw`).

To check a machine's address:

```bash
vagrant ssh aguediriSW -c "ip -4 a"
```

## Stop or delete

```bash
vagrant halt          # stop both machines
vagrant destroy -f    # delete both machines
```

Run `vagrant destroy -f` before starting Part 2: both parts use the name `aguediriS` and the IP `192.168.56.110`.
