#!/bin/bash
set -e

echo "========== Kurulum basliyor =========="

# Swap kapat
swapoff -a
sed -i '/ swap / s/^\(.*\)$/#\1/g' /etc/fstab

# Kernel modulleri
cat <<EOF | tee /etc/modules-load.d/k8s.conf
overlay
br_netfilter
EOF

modprobe overlay
modprobe br_netfilter

# Sysctl ayarlari
cat <<EOF | tee /etc/sysctl.d/k8s.conf
net.bridge.bridge-nf-call-iptables  = 1
net.bridge.bridge-nf-call-ip6tables = 1
net.ipv4.ip_forward                 = 1
EOF

sysctl --system

# Paketleri guncelle
apt-get update -y
apt-get install -y apt-transport-https ca-certificates curl gnupg lsb-release

# Docker kurulumu
echo "========== Docker kuruluyor =========="
mkdir -p /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /etc/apt/keyrings/docker.gpg

echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
  $(lsb_release -cs) stable" | tee /etc/apt/sources.list.d/docker.list > /dev/null

apt-get update -y
apt-get install -y docker-ce docker-ce-cli containerd.io

# containerd yapilandirmasi
containerd config default | tee /etc/containerd/config.toml > /dev/null
sed -i 's/SystemdCgroup = false/SystemdCgroup = true/g' /etc/containerd/config.toml
systemctl restart containerd
systemctl enable containerd

systemctl start docker
systemctl enable docker
usermod -aG docker vagrant

# Kubernetes kurulumu
echo "========== Kubernetes kuruluyor =========="
curl -fsSL https://pkgs.k8s.io/core:/stable:/v1.29/deb/Release.key | gpg --dearmor -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg

echo "deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/v1.29/deb/ /" | \
  tee /etc/apt/sources.list.d/kubernetes.list

apt-get update -y
apt-get install -y kubelet kubeadm kubectl
apt-mark hold kubelet kubeadm kubectl
systemctl enable kubelet

# Master node olarak baslatma (tek node cluster - taint kaldirilacak)
MASTER_IP="192.168.50.10"

kubeadm init \
  --apiserver-advertise-address=$MASTER_IP \
  --pod-network-cidr=10.244.0.0/16 \
  --node-name serenay

# kubectl yapilandirmasi
mkdir -p /home/vagrant/.kube
cp -i /etc/kubernetes/admin.conf /home/vagrant/.kube/config
chown vagrant:vagrant /home/vagrant/.kube/config

export KUBECONFIG=/etc/kubernetes/admin.conf

# Flannel CNI kurulumu
kubectl apply -f https://raw.githubusercontent.com/flannel-io/flannel/master/Documentation/kube-flannel.yml

# Tek node cluster - master taint'i kaldir ki pod'lar schedule edilebilsin
kubectl taint nodes serenay node-role.kubernetes.io/control-plane:NoSchedule- || true

# Node'un Ready olmasini bekle
echo "========== Node'un hazir olmasini bekliyoruz =========="
for i in $(seq 1 60); do
  if kubectl get nodes | grep -q " Ready"; then
    echo "Node hazir!"
    break
  fi
  echo "Bekleniyor... ($i/60)"
  sleep 5
done

# Nginx deploy
echo "========== Nginx deploy ediliyor =========="
kubectl apply -f /vagrant/manifests/nginx-deployment.yaml
kubectl apply -f /vagrant/manifests/nginx-service.yaml

# Pod'larin baslamasini bekle
echo "========== Pod'larin baslamasini bekliyoruz =========="
kubectl wait --for=condition=available --timeout=120s deployment/nginx-deployment

echo ""
echo "========== KURULUM TAMAMLANDI =========="
kubectl get nodes
echo ""
kubectl get pods -o wide
echo ""
kubectl get services
echo ""
echo "============================================"
echo "Nginx web sunucusu: http://192.168.50.10:30080"
echo "============================================"
