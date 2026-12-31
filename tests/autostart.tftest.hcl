mock_provider "libvirt" {
  # The output of the module reads the address of each VM.
  mock_resource "libvirt_domain" {
    defaults = {
      network_interface = { addresses = ["192.0.2.10"] }
    }
  }
}

variables {
  nodes             = ["n1", "n2"]
  pool              = "t"
  libvirt_disk_path = "/var/lib/libvirt/pool/t"
}

run "every_vm_starts_with_its_host" {
  command = apply

  assert {
    condition     = length(libvirt_domain.kubernetes) == 2 && alltrue([for d in libvirt_domain.kubernetes : d.autostart == true])
    error_message = "a VM without autostart stays off after its host reboots"
  }
}
