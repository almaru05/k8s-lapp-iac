#!/bin/bash
set -e

cd /home/user/ansible-k8s
terraform output -raw ansible_inventory > inventory.ini

echo "🔵 Inventario generado:"
cat inventory.ini

# Espera explícitamente a que las máquinas respondan por SSH
echo "🔵 Esperando a que las máquinas estén disponibles por SSH..."
for host in $(awk '/ansible_host/ {print $2}' inventory.ini | cut -d= -f2); do
  echo -n "Probando conexión SSH a $host..."
  until ssh -o StrictHostKeyChecking=no -o ConnectTimeout=10 -i ~/.ssh/id_rsa user@$host 'echo Conectado' &>/dev/null; do
    echo -n "."
    sleep 5
  done
  echo " conectado ✅"
done

echo "🟢 Ejecutando playbook..."
ansible-playbook -i inventory.ini playbooks/kubernetes-completo.yml
