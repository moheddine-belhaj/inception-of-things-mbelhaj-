# Part 2: K3s and three applications

One virtual machine runs K3s in server mode with three web applications. An Ingress picks the application from the host name of the request.

| Machine | IP | CPU | RAM |
|---|---|---|---|
| `aguediriS` | `192.168.56.110` | 1 | 2048 MB |

It runs Rocky Linux 10.3.

| Request host | Application | Replicas |
|---|---|---|
| `app1.com` | app1 | 1 |
| `app2.com` | app2 | 3 |
| anything else | app3 (default) | 1 |

## Files

| File | Purpose |
|---|---|
| `Vagrantfile` | Defines the machine and runs the provisioning steps |
| `scripts/server.sh` | Installs K3s in server mode |
| `scripts/apps.sh` | Waits for the node to be `Ready`, then applies the manifests |
| `confs/app1.yaml`, `app2.yaml`, `app3.yaml` | One Deployment and one Service per application |
| `confs/ingress.yaml` | Routing rules by host name |

## What we did

- Named the machine `aguediriS` in Vagrant, as the hostname and in VirtualBox.
- Installed K3s on the private network interface, keeping the bundled Traefik as the Ingress controller and disabling metrics-server.
- Used the `hashicorp/http-echo` image, so each application answers with its own text (`Hello from app1`, and so on).
- Gave app2 three replicas.
- Wrote one Ingress rule without a host, which sends all other requests to app3.
- Copied `confs/` into the machine and applied it automatically during `vagrant up`.

## How to run

Run these commands inside the host VM (see [../host/README.md](../host/README.md)), where the project is copied to `~/IoT`.

If Part 1 is still running, delete it first, because it uses the same machine name and IP:

```bash
cd ~/IoT/p1 && vagrant destroy -f
```

Then start Part 2:

```bash
cd ~/IoT/p2
vagrant up
```

## Check that it works

The applications can take a minute or two to start after `vagrant up` finishes.

```bash
vagrant ssh aguediriS -c "/usr/local/bin/kubectl get all,ingress"
```

All pods should be `Running`, including three for app2.

From the host VM, test the routing:

```bash
curl -H "Host: app1.com" http://192.168.56.110    # Hello from app1
curl -H "Host: app2.com" http://192.168.56.110    # Hello from app2
curl http://192.168.56.110                        # Hello from app3
```

To test in a browser, add this line to `/etc/hosts` in the host VM, then open `http://app1.com` or `http://app2.com`:

```
192.168.56.110 app1.com app2.com
```

## Apply a change to the manifests

```bash
vagrant provision
```

## Stop or delete

```bash
vagrant halt          # stop the machine
vagrant destroy -f    # delete the machine
```
