#!/bin/bash
set -e

# Ortak kurulumu calistir
source /vagrant/scripts/common.sh

echo "========== Master node kuruluyor =========="

# kubeadm ile cluster baslatma
MASTER_IP="192.168.50.10"

kubeadm init \
  --apiserver-advertise-address=$MASTER_IP \
  --pod-network-cidr=10.244.0.0/16 \
  --node-name serenay-master

# kubectl yapilandirmasi (vagrant kullanicisi icin)
mkdir -p /home/vagrant/.kube
cp -i /etc/kubernetes/admin.conf /home/vagrant/.kube/config
chown vagrant:vagrant /home/vagrant/.kube/config

# root icin de kubectl yapilandirmasi
export KUBECONFIG=/etc/kubernetes/admin.conf

# Flannel CNI kurulumu (pod network)
su - vagrant -c "kubectl apply -f https://raw.githubusercontent.com/flannel-io/flannel/master/Documentation/kube-flannel.yml"

# Worker node'un join komutu icin token olustur ve kaydet
kubeadm token create --print-join-command > /vagrant/scripts/join-command.sh
chmod +x /vagrant/scripts/join-command.sh

echo "========== Master node kurulumu tamamlandi =========="
echo "Worker node'un katilmasi icin join komutu /vagrant/scripts/join-command.sh dosyasina kaydedildi."
