# Inception-of-Things — Host VM setup (42 PC)

The subject requires the whole project to run inside a VM. This guide creates that **host VM** on a 42 PC (no sudo) with **Vagrant + Ansible**. Inside it, Vagrant/VirtualBox will later run the `p1`/`p2` VMs (nested virtualization).

```mermaid
flowchart LR
  PC[42 PC<br/>Vagrant + Ansible + VirtualBox] -->|vagrant up| HV[Host VM iot-host<br/>Ubuntu 26.04 + XFCE]
  HV -->|later| P1[p1 / p2 Vagrant VMs]
  HV -->|later| P3[p3 k3d + Argo CD]
```

| What | Value |
|---|---|
| Host VM box | `bento/ubuntu-26.04` |
| Resources | 4 CPU, 8 GB RAM, nested VT-x on |
| Storage | `/home/$USER/goinfre/vagrant_storage` |
| Login | `vagrant` / `vagrant` |

---

## 1. Install Vagrant (no sudo)

```bash
mkdir -p ~/.local/bin && cd /tmp
V=$(curl -s https://checkpoint-api.hashicorp.com/v1/check/vagrant | python3 -c 'import sys,json;print(json.load(sys.stdin)["current_version"])')
curl -LO "https://releases.hashicorp.com/vagrant/${V}/vagrant_${V}_linux_amd64.zip"
unzip -o "vagrant_${V}_linux_amd64.zip" -d ~/.local/bin
chmod +x ~/.local/bin/vagrant
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.zshrc
source ~/.zshrc && hash -r
vagrant --version
```

## 2. Install Ansible (no sudo)

```bash
python3 -m venv ~/ansible-venv
~/ansible-venv/bin/pip install ansible-core
echo 'export PATH="$HOME/ansible-venv/bin:$PATH"' >> ~/.zshrc
source ~/.zshrc
ansible-galaxy collection install community.general
ansible --version
VBoxManage --version
```

## 3. Create the host VM files

Keep them **outside** the project repo (`p1`, `p2`, `p3` are only for the subject).

```bash
mkdir -p ~/project/IoT/host && cd ~/project/IoT/host
touch ansible.cfg vars.yml 00-prepare-pc.yml Vagrantfile 01-setup-host.yml
```

| File | Purpose |
|---|---|
| `ansible.cfg` | Ansible defaults |
| `vars.yml` | goinfre paths |
| `00-prepare-pc.yml` | Runs on the PC: goinfre folders, VirtualBox machine folder, `VAGRANT_HOME` |
| `Vagrantfile` | Creates the host VM, runs `01-setup-host.yml` as provisioner |
| `01-setup-host.yml` | Runs in the VM: XFCE + Firefox, blocks KVM, installs VirtualBox + Vagrant, reboots, checks |

### `Vagrantfile`
```ruby
Vagrant.configure("2") do |config|
  config.vm.box = "bento/ubuntu-26.04"
  config.vm.hostname = "iot-host"

  config.vm.provider "virtualbox" do |vb|
    vb.name = "iot-host"
    vb.gui = true
    vb.cpus = 4
    vb.memory = 8192
    vb.customize ["modifyvm", :id, "--nested-hw-virt", "on", "--vram", "128", "--graphicscontroller", "vmsvga"]
  end

  config.vm.provision "ansible" do |ansible|
    ansible.playbook = "01-setup-host.yml"
    ansible.compatibility_mode = "2.0"
  end
end
```

> See the other files in this folder for the playbook contents.

## 4. Point storage to goinfre

```bash
cd ~/project/IoT/host
ansible-playbook 00-prepare-pc.yml
source ~/.zshrc
echo $VAGRANT_HOME
```

Run `source ~/.zshrc` **before** `vagrant up`, otherwise the box downloads to your home (quota).

## 5. Create and provision the VM

```bash
vagrant up
```

A VirtualBox window opens. Log in with `vagrant` / `vagrant`.

Useful commands:

```bash
vagrant ssh          # shell in the VM
vagrant provision    # re-run Ansible only
vagrant halt         # stop the VM
vagrant destroy -f   # delete the VM
```

## 6. Verify (inside the VM)

```bash
grep -cE 'vmx|svm' /proc/cpuinfo           # must be > 0
lsmod | grep '^kvm' || echo "kvm not loaded: OK"
VBoxManage --version
vagrant --version
```

---

## Troubleshooting

| Problem | Fix |
|---|---|
| `vagrant: command not found` after install | `~/.local/bin` not in `PATH`: append the export line again, `source ~/.zshrc`, `hash -r` |
| `vagrant` fails with FUSE / AppImage error | `cd ~/goinfre && ~/.local/bin/vagrant --appimage-extract && mv squashfs-root vagrant-app && ln -sf ~/goinfre/vagrant-app/AppRun ~/.local/bin/vagrant` |
| Box downloaded into home | `VAGRANT_HOME` not loaded: `source ~/.zshrc` then `vagrant up` again |
| VT flags = 0 in the VM | Nested virt not applied: on the PC run `VBoxManage showvminfo iot-host \| grep -i nested` |
| `VERR_VMX_IN_VMX_ROOT_MODE` in the VM | KVM still loaded: `vagrant provision` (blacklists KVM) and reboot |
| PC has < 16 GB RAM | Set `vb.memory = 6144` in the `Vagrantfile` |
| Login has a trailing dash (e.g. `mbelhaj-`) | Normal at 42; scripts use `$USER`, so paths stay correct |
