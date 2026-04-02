#!/bin/bash
set -e

# Ortak kurulumu calistir
source /vagrant/scripts/common.sh

echo "========== Worker node cluster'a katiliyor =========="

# Master'dan alinan join komutunu calistir
bash /vagrant/scripts/join-command.sh

echo "========== Worker node basariyla cluster'a katildi =========="
