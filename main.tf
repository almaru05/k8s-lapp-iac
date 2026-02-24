terraform {
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "0.73.1"
    }
  }
}

provider "proxmox" {
  endpoint = "https://<PROXMOX_IP>:8006/"
  username = "root@pam"
  password = "<PROXMOX_PASSWORD>"
  insecure = true
}

resource "proxmox_virtual_environment_vm" "HAPROXY" {
  count           = 2
  name            = "haproxy-${count.index + 1}"
  node_name       = "pv2"
  vm_id           = 298 + count.index
  machine         = "q35"
  bios            = "seabios"
  stop_on_destroy = true

  initialization {
    user_account {
      username = "user"
      password = "<VM_PASSWORD>"
      keys     = [file("~/.ssh/id_rsa.pub")]
    }
    ip_config {
      ipv4 {
        address = "192.168.1.${227 + count.index}/24"
        gateway = "192.168.1.1"
      }
    }
  }

  network_device {
    model  = "virtio"
    bridge = "vmbr0"
  }

  cpu {
    cores   = 2
    sockets = 1
    type    = "host"
  }

  memory {
    dedicated = 1024
  }

  disk {
    datastore_id = "local-lvm"
    file_id      = "local:iso/noble-server-cloudimg-amd64.img"
    interface    = "virtio0"
    iothread     = true
    discard      = "on"
    size         = 16
    file_format  = "raw"
  }
}

# Recurso para la VM Master (rango de IPs 230 a 240)
resource "proxmox_virtual_environment_vm" "master_vm" {
  count           = 3
  name            = "kubernetes-master-${count.index + 1}"
  node_name       = "pv2"
  vm_id           = 301 + count.index
  machine         = "q35"
  bios            = "seabios"
  stop_on_destroy = true

  initialization {
    user_account {
      username = "user"
      password = "<VM_PASSWORD>"
      keys     = [file("~/.ssh/id_rsa.pub")]
    }
    ip_config {
      ipv4 {
        address = "192.168.1.${231 + count.index}/24"
        gateway = "192.168.1.1"
      }
    }
  }

  network_device {
    model  = "virtio"
    bridge = "vmbr0"
  }

  cpu {
    cores   = 4
    sockets = 1
    type    = "host"
  }

  memory {
    dedicated = 4096
  }

  disk {
    datastore_id = "local-lvm"
    file_id      = "local:iso/noble-server-cloudimg-amd64.img"
    interface    = "virtio0"
    iothread     = true
    discard      = "on"
    size         = 16
    file_format  = "raw"
  }
}

# Recurso para las VMs Workers (rango de IPs 241 a 254)
variable "worker_count" {
  type    = number
  default = 0
}

resource "proxmox_virtual_environment_vm" "worker_vm" {
  count           = var.worker_count
  name            = "kubernetes-worker-${count.index + 1}"
  node_name       = "pv2"
  vm_id           = 405 + count.index
  machine         = "q35"
  bios            = "seabios"
  stop_on_destroy = true

  initialization {
    user_account {
      username = "user"
      password = "<VM_PASSWORD>"
      keys     = [file("~/.ssh/id_rsa.pub")]
    }
    ip_config {
      ipv4 {
        address = "192.168.1.${240 + count.index}/24"
        gateway = "192.168.1.1"
      }
    }
  }

  network_device {
    model  = "virtio"
    bridge = "vmbr0"
  }

  cpu {
    cores   = 4
    sockets = 1
    type    = "host"
  }

  memory {
    dedicated = 4096
  }

  disk {
    datastore_id = "local-lvm"
    file_id      = "local:iso/noble-server-cloudimg-amd64.img"
    interface    = "virtio0"
    iothread     = true
    discard      = "on"
    size         = 16
    file_format  = "raw"
  }
}
