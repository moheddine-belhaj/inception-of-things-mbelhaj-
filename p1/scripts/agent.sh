#!/bin/bash
# Install K3s in agent mode on 192.168.56.111 and join the server
set -e
NODE_IP=$1
SERVER_IP=$2
TOKEN=$3
IFACE=$(ip -4 -o addr | awk -v ip="$NODE_IP/" 'index($4, ip) == 1 {print $2}')
NAT_IF=$(ip -4 -o addr | awk '/ 10\.0\.2\./{print $2}')

ip route replace default via 10.0.2.2 dev "$NAT_IF"
systemctl disable --now firewalld || true

curl -sfL https://get.k3s.io | K3S_URL="https://$SERVER_IP:6443" K3S_TOKEN="$TOKEN" \
  INSTALL_K3S_EXEC="agent --node-ip $NODE_IP --flannel-iface $IFACE" sh -