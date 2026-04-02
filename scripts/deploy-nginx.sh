#!/bin/bash
echo "========== Nginx deploy ediliyor =========="

# Nginx Deployment olustur
kubectl apply -f /vagrant/manifests/nginx-deployment.yaml

# Nginx Service olustur (NodePort ile disariya ac)
kubectl apply -f /vagrant/manifests/nginx-service.yaml

echo ""
echo "========== Deployment durumu =========="
kubectl get deployments

echo ""
echo "========== Pod durumu =========="
kubectl get pods -o wide

echo ""
echo "========== Service durumu =========="
kubectl get services

echo ""
echo "============================================"
echo "Nginx web sunucusuna erisim:"
echo "  http://192.168.50.10:30080"
echo "============================================"
