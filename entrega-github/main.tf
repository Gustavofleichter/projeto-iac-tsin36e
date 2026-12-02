resource "libvirt_volume" "ubuntu-base" {
  name   = "ubuntu-base"
  pool   = "default"
  source = "file://${pathexpand(var.image_source_path)}"
  format = "qcow2"
}

resource "libvirt_volume" "vm-disk" {
  for_each       = var.vms
  name           = "${each.key}.qcow2"
  pool           = "default"
  base_volume_id = libvirt_volume.ubuntu-base.id
}

locals {
  private_key = file(pathexpand(var.ssh_private_key_file))
  public_key  = file(pathexpand(var.ssh_public_key_file))
}

data "template_file" "user_data" {
  for_each = var.vms
  template = file("${path.module}/cloud_init.yaml")
  vars = {
    hostname        = each.key
    ssh_public_key  = local.public_key
    ssh_private_key = local.private_key
    domain          = var.net_domain
  }
}

data "template_file" "network_config" {
  template = file("${path.module}/network_config.cfg")
}

resource "libvirt_cloudinit_disk" "commoninit" {
  for_each       = var.vms
  name           = "${each.key}-commoninit.iso"
  user_data      = data.template_file.user_data[each.key].rendered
  network_config = data.template_file.network_config.rendered
}

resource "libvirt_domain" "domain-ubuntu" {
  for_each = var.vms
  name     = each.key
  memory   = each.value.memory
  vcpu     = each.value.vcpu

  cloudinit = libvirt_cloudinit_disk.commoninit[each.key].id

  network_interface {
    network_name   = libvirt_network.ansible_net.name
    wait_for_lease = true
  }

  console {
    type        = "pty"
    target_type = "virtio"
    target_port = "1"
  }

  disk {
    volume_id = libvirt_volume.vm-disk[each.key].id
  }

  graphics {
    type        = "spice"
    listen_type = "address"
    autoport    = true
  }
}

resource "libvirt_network" "ansible_net" {
  name      = "ansible_net"
  mode      = "nat"
  domain    = var.net_domain
  addresses = [var.net_address]

  dhcp {
    enabled = true
  }

  dns {
    enabled    = true
    local_only = true
  }
}

resource "local_file" "ansible_inventory" {
  depends_on = [libvirt_domain.domain-ubuntu]

  filename = "${path.module}/ansible/inventory.ini"

  content = <<-EOT
    [proxy]
    proxy ansible_host=${libvirt_domain.domain-ubuntu["proxy"].network_interface[0].addresses[0]}

    [aplicacao]
    aplicacao ansible_host=${libvirt_domain.domain-ubuntu["aplicacao"].network_interface[0].addresses[0]}

    [banco]
    banco ansible_host=${libvirt_domain.domain-ubuntu["banco"].network_interface[0].addresses[0]}

    [all:vars]
    ansible_user=ansible
    ansible_ssh_private_key_file=${var.ssh_private_key_file}
    ansible_python_interpreter=/usr/bin/python3
  EOT
}
