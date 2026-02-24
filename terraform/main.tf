terraform {
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "0.73.1"
    }
  }
}

provider "proxmox" {
  endpoint  = "https://192.168.1.6:8006/"
  api_token = "root@pam!terraform=c028b3c8-9960-4cf7-bc65-e38bfb755dde"
  insecure  = true
  
  # Configuración SSH
  ssh {
    agent    = true
    username = "root"
    password = "P@ssw0rd"
  }
}

# Ha_proxy
resource "proxmox_virtual_environment_vm" "HAPROXY" {
  count      = 2
  name       = "haproxy-${count.index + 1}"
  node_name = count.index == 0 ? "pv1" : "pv2"
  vm_id      = 200 + count.index
  machine    = "q35"
  bios       = "seabios"
  stop_on_destroy = true

  initialization {
    user_account {
      username = "user"
      password = "1234"
      keys     = [file("~/.ssh/id_rsa.pub")]
    }
    ip_config {
      ipv4 {
        address = "192.168.1.${200 + count.index}/24"
        gateway = "192.168.1.1"
      }
    }
  }

  network_device {
    model   = "virtio"
    bridge  = "vmbr0"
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
    file_id      = "local:iso/jammy-server-cloudimg-amd64.img"
    interface    = "virtio0"
    iothread     = true
    discard      = "on"
    size         = 16
    file_format  = "raw"
  }
}

# Monitoring
resource "proxmox_virtual_environment_vm" "monitoring" {
  count      = 1
  name       = "monitoring"
  node_name = "pv2"
  vm_id      = 203 + count.index
  machine    = "q35"
  bios       = "seabios"
  stop_on_destroy = true

  initialization {
    user_account {
      username = "user"
      password = "1234"
      keys     = [file("~/.ssh/id_rsa.pub")]
    }
    ip_config {
      ipv4 {
        address = "192.168.1.${203 + count.index}/24"
        gateway = "192.168.1.1"
      }
    }
  }

  network_device {
    model   = "virtio"
    bridge  = "vmbr0"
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
    file_id      = "local:iso/jammy-server-cloudimg-amd64.img"
    interface    = "virtio0"
    iothread     = true
    discard      = "on"
    size         = 16
    file_format  = "raw"
  }
}

# Master
resource "proxmox_virtual_environment_vm" "master_vm" {
  count      = 3
  name       = "kubernetes-master-${count.index + 1}"
  node_name = count.index == 0 ? "pv1" : "pv2"
  vm_id      = 205 + count.index
  machine    = "q35"
  bios       = "seabios"
  stop_on_destroy = true

  initialization {
    user_account {
      username = "user"
      password = "1234"
      keys     = [file("~/.ssh/id_rsa.pub")]
    }
    ip_config {
      ipv4 {
        address = "192.168.1.${205 + count.index}/24"
        gateway = "192.168.1.1"
      }
    }
  }

  network_device {
    model   = "virtio"
    bridge  = "vmbr0"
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
    file_id      = "local:iso/jammy-server-cloudimg-amd64.img"
    interface    = "virtio0"
    iothread     = true
    discard      = "on"
    size         = 16
    file_format  = "raw"
  }
}

# Worker
resource "proxmox_virtual_environment_vm" "worker_vm" {
  count      = 3
  name       = "kubernetes-worker-${count.index + 1}"
  node_name  = count.index == 0 ? "pv2" : "pv1"
  vm_id      = 215 + count.index
  machine    = "q35"
  bios       = "seabios"
  stop_on_destroy = true

  initialization {
    user_account {
      username = "user"
      password = "1234"
      keys     = [file("~/.ssh/id_rsa.pub")]
    }
    ip_config {
      ipv4 {
        address = "192.168.1.${215 + count.index}/24"
        gateway = "192.168.1.1"
      }
    }
  }

  network_device {
    model   = "virtio"
    bridge  = "vmbr0"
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
    file_id      = "local:iso/jammy-server-cloudimg-amd64.img"
    interface    = "virtio0"
    iothread     = true
    discard      = "on"
    size         = 16
    file_format  = "raw"
  }
}
