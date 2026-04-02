# Kubernetes Lab - Serenay Toptan

Vagrant ile Ubuntu uzerinde Docker ve Kubernetes cluster kurulumu. Master ve Worker node ile Nginx web sunucusu deploy edilmesi.

## Gereksinimler

- [VirtualBox](https://www.virtualbox.org/wiki/Downloads)
- [Vagrant](https://www.vagrantup.com/downloads)

## Cluster Yapisi

| Node | Hostname | IP | Rol |
|------|----------|-----|-----|
| Master | serenay-master | 192.168.50.10 | Control Plane |
| Worker | serenay-worker | 192.168.50.11 | Worker Node |

- **OS:** Ubuntu 20.04 (bento/ubuntu-20.04)
- **RAM:** 2048 MB
- **CPU:** 2 core
- **Container Runtime:** Docker + containerd
- **Kubernetes:** v1.29 (kubeadm)
- **CNI:** Flannel

## Kurulum Adimlari

### 1. Cluster'i Baslat

```bash
vagrant up
```

Bu komut sirasiyla:
- Master node'u olusturur, Docker ve Kubernetes kurar, cluster'i baslatir
- Worker node'u olusturur, Docker ve Kubernetes kurar, cluster'a katilir

> **Not:** Ilk kurulum 10-15 dakika surebilir.

### 2. Master Node'a Baglan

```bash
vagrant ssh serenay-master
```

### 3. Cluster Durumunu Kontrol Et

```bash
kubectl get nodes
```

Beklenen cikti:
```
NAME              STATUS   ROLES           AGE   VERSION
serenay-master    Ready    control-plane   Xm    v1.29.x
serenay-worker    Ready    <none>          Xm    v1.29.x
```

### 4. Nginx Deploy Et

```bash
bash /vagrant/scripts/deploy-nginx.sh
```

### 5. Nginx'e Eris

Tarayicidan asagidaki adrese git:

```
http://192.168.50.10:30080
```

Nginx karsilama sayfasini gormelisin.

## Faydali Komutlar

```bash
# Pod'lari listele
kubectl get pods -o wide

# Servisleri listele
kubectl get services

# Deployment durumu
kubectl get deployments

# Pod detaylari
kubectl describe pod <pod-adi>

# Pod loglari
kubectl logs <pod-adi>
```

## Temizlik

```bash
# VM'leri durdur
vagrant halt

# VM'leri tamamen sil
vagrant destroy -f
```
