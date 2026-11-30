mock_provider "libvirt" {}

variables {
  nodes             = ["n1", "n2"]
  pool              = "t"
  libvirt_disk_path = "/var/lib/libvirt/pool/t"
}

run "without_keys_nothing_changes" {
  command = plan

  assert {
    condition     = alltrue([for d in libvirt_cloudinit_disk.commoninit : d.user_data == null])
    error_message = "no cloud-init user data may be rendered when no key is given"
  }
}

run "keys_create_the_login_user" {
  command = plan

  variables {
    cluster_user        = "packer"
    ssh_authorized_keys = ["ssh-ed25519 AAAATEST test@example"]
  }

  assert {
    condition     = alltrue([for d in libvirt_cloudinit_disk.commoninit : startswith(d.user_data, "#cloud-config\n")])
    error_message = "user data must start with the cloud-config marker"
  }

  assert {
    condition = alltrue([for d in libvirt_cloudinit_disk.commoninit : (
      yamldecode(trimprefix(d.user_data, "#cloud-config\n")).users[0].name == "packer" &&
      yamldecode(trimprefix(d.user_data, "#cloud-config\n")).users[0].ssh_authorized_keys == ["ssh-ed25519 AAAATEST test@example"]
    )])
    error_message = "the login user and its key must be in the user data"
  }

  assert {
    condition = alltrue([for d in libvirt_cloudinit_disk.commoninit : (
      yamldecode(trimprefix(d.user_data, "#cloud-config\n")).users[0].lock_passwd == true &&
      yamldecode(trimprefix(d.user_data, "#cloud-config\n")).ssh_pwauth == false
    )])
    error_message = "password logins must stay disabled"
  }
}

run "an_invalid_user_name_is_rejected" {
  command = plan

  variables {
    cluster_user        = "Bad User"
    ssh_authorized_keys = ["ssh-ed25519 AAAATEST test@example"]
  }

  expect_failures = [var.cluster_user]
}
