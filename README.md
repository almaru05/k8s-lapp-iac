# Entorno LAPP (Linux, Apache, PostgreSQL, PHP) en Kubernetes

Este repositorio contiene la infraestructura como código (IaC) y la configuración de Ansible para desplegar un entorno LAPP escalable y resiliente sobre un clúster de Kubernetes, aprovisionado en Proxmox utilizando Terraform.

## Arquitectura

- **Infraestructura**: Desplegada en Proxmox con Terraform.
- **Balanceador**: HAProxy configurado con Keepalived para alta disponibilidad.
- **Orquestación**: Clúster de Kubernetes (K8s) con 1 Master y N Workers.
- **Base de Datos**: PostgreSQL gestionado con Zalando Postgres Operator (Spilo).
- **Almacenamiento**: Persistent Volumes locales configurados automáticamente.
- **Seguridad**: Configuración SSL/TLS con Let's Encrypt para el servidor Apache.

## Requisitos

- Terraform
- Ansible
- Acceso SSH a los nodos Proxmox
- Imágenes de Ubuntu (Noble/Jammy) disponibles en el datastore de Proxmox.

## Despliegue

1. **Aprovisionamiento con Terraform**:
   ```bash
   terraform init
   terraform apply
   ```

2. **Configuración con Ansible**:
   Asegúrate de actualizar el `inventory.ini` con las IPs generadas y de proporcionar las credenciales necesarias en `group_vars/all.yml` (marcadas como `<SECRET>`).

   ```bash
   # Instalar Kubernetes
   ./runa_ansible.sh
   # O directamente
   ansible-playbook -i inventory.ini playbooks/kubernetes-completo.yml
   ```

3. **Despliegue de la aplicación LAPP**:
   ```bash
   ansible-playbook -i inventory.ini playbooks/deploy-apps/lapp/main-lapp-k8s.yml
   ```

## Notas Importantes

> [!WARNING]
> Las credenciales de Proxmox, Docker Hub y la base de datos se han redactado por seguridad. Debes sustituirlas en los archivos `main.tf` y `group_vars/all.yml` antes de ejecutar los scripts.

---
Proyecto desarrollado para el módulo M14 - Entorno LAPP en Kubernetes.
