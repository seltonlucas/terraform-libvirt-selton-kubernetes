module "groundwork" {
  source            = "git::https://github.com/seltonlucas/terraform-libvirt-selton-groundwork.git?ref=0.0.4"
  pool              = var.pool
  libvirt_disk_path = var.libvirt_disk_path
  nodes             = var.nodes
}

resource "libvirt_volume" "ubuntu-kubernetes" {
  count  = length(var.nodes)
  name   = "ubuntuqcow-${var.nodes[count.index]}"
  pool   = module.groundwork["pool"]
  source = var.img
  format = "qcow2"
}

locals {
  # A login user is only created when at least one public key is given; without one the disk carries no user data.
  user_data = length(var.ssh_authorized_keys) == 0 ? null : "#cloud-config\n${yamlencode({
    ssh_pwauth = false
    users = [{
      name                = var.cluster_user
      sudo                = "ALL=(ALL) NOPASSWD:ALL"
      shell               = "/bin/bash"
      lock_passwd         = true
      ssh_authorized_keys = var.ssh_authorized_keys
    }]
  })}"
}

resource "libvirt_cloudinit_disk" "commoninit" {
  count     = length(var.nodes)
  name      = "${var.nodes[count.index]}-commoninit.iso"
  pool      = module.groundwork["pool"]
  user_data = local.user_data
}

resource "libvirt_domain" "kubernetes" {
  count  = length(var.nodes)
  name   = var.nodes[count.index]
  memory = var.memory
  vcpu   = var.vcpus

  # Start the VM again when its host reboots.
  autostart = true

  cloudinit = libvirt_cloudinit_disk.commoninit[count.index].id

  network_interface {
    network_name   = module.groundwork.network[count.index]
    wait_for_lease = true
    hostname       = var.nodes[count.index]
  }

  console {
    type        = "pty"
    target_port = "0"
    target_type = "serial"
  }

  console {
    type        = "pty"
    target_port = "1"
    target_type = "virtio"
  }

  disk {
    volume_id = libvirt_volume.ubuntu-kubernetes[count.index].id
  }

  cpu {
    mode = "host-passthrough"
  }

  qemu_agent = true

}
