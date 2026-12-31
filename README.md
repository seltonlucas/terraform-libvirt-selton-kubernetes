# terraform-libvirt-selton-kubernetes

Terraform module that creates one libvirt VM per node, with the pool and networks of the groundwork module.

## Changes versus upstream

Net differences from upstream `main`, by commit:

| Commit | Subject | Effect |
|---|---|---|
| `0c984a6` | ip_address output | Adds an output with the address of each VM. |
| `ece1e66` | Making output more clear | Renames it to `domain`. The pipeline reads `domain[].address`. |
| `fc38ae1` | host-passthrough | CPU mode `host-passthrough`. |
| `24beee5` | cloud-init: create a login user from ssh_authorized_keys | Adds `cluster_user` and `ssh_authorized_keys`. Without keys, no user data is written. |
| `d26710d` | main: load groundwork 0.0.3 over https | Loads groundwork over https. Makes the default `libvirt_disk_path` absolute. |
| `5df0886` | Merge main into the 0.0.3 line, keeping the 0.0.3 tree | Keeps libvirt provider 0.8.3. Upstream `main` has 0.7.6. |
| `4b2ddf9` | main: start each VM with its host, groundwork 0.0.4 | libvirt starts the VM and its network when it starts itself. |

## What it creates

| Object | Name |
|---|---|
| VM, per node | `<node>` |
| Volume made from `img`, per node | `ubuntuqcow-<node>` |
| Cloud-init disk, per node | `<node>-commoninit.iso` |
| Pool, from groundwork | `pool-<pool>` |
| Network, per node, from groundwork | `<node>-net` |

The VM cleanup of the on-demand pipeline relies on the last three names. With keys in `ssh_authorized_keys`, the user data creates `cluster_user` with passwordless sudo, a locked password and `ssh_pwauth` false.

## Prerequisite

The libvirt host needs a Linux bridge `br0`. Every `<node>-net` network attaches to it.

## Usage

```hcl
module "kubernetes" {
  source   = "git::https://github.com/<owner>/terraform-libvirt-selton-kubernetes.git?ref=<tag>"
  for_each = var.config

  img               = each.value.img
  libvirt_disk_path = each.value.libvirt_disk_path
  memory            = each.value.memory
  vcpus             = each.value.vcpus
  nodes             = each.value.nodes
  pool              = each.value.pool

  # Optional per entry.
  cluster_user        = try(each.value.cluster_user, "packer")
  ssh_authorized_keys = try(each.value.ssh_authorized_keys, [])
}
```

## Release

1. Release the groundwork module (see its README).
2. Set `ref=<groundwork-tag>` in the `groundwork` source in `main.tf`, regenerate the tables (see Reference) and commit.
3. Tag this repository: `git tag <tag> && git push origin <tag>`.
4. In the pipeline repository, set `ref=<tag>` in the `kubernetes` source in `main.tf`.

Never move a published tag. A fix gets its own tag.

## Reference

Regenerate the tables below with `terraform-docs markdown table --output-file README.md --output-mode inject .`. Do not edit them by hand.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.9.0 |
| <a name="requirement_libvirt"></a> [libvirt](#requirement\_libvirt) | 0.8.3 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_libvirt"></a> [libvirt](#provider\_libvirt) | 0.8.3 |

## Modules

| Name | Source | Version |
| ---- | ------ | ------- |
| <a name="module_groundwork"></a> [groundwork](#module\_groundwork) | git::https://github.com/seltonlucas/terraform-libvirt-selton-groundwork.git | 0.0.4 |

## Resources

| Name | Type |
| ---- | ---- |
| [libvirt_cloudinit_disk.commoninit](https://registry.terraform.io/providers/dmacvicar/libvirt/0.8.3/docs/resources/cloudinit_disk) | resource |
| [libvirt_domain.kubernetes](https://registry.terraform.io/providers/dmacvicar/libvirt/0.8.3/docs/resources/domain) | resource |
| [libvirt_volume.ubuntu-kubernetes](https://registry.terraform.io/providers/dmacvicar/libvirt/0.8.3/docs/resources/volume) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_cluster_user"></a> [cluster\_user](#input\_cluster\_user) | Login user created by cloud-init when ssh\_authorized\_keys is not empty | `string` | `"packer"` | no |
| <a name="input_img"></a> [img](#input\_img) | Path to the image that will be used | `string` | `"https://cloud-images.ubuntu.com/jammy/current/jammy-server-cloudimg-amd64.img"` | no |
| <a name="input_libvirt_disk_path"></a> [libvirt\_disk\_path](#input\_libvirt\_disk\_path) | Path to libvirt the pool | `string` | `"/var/lib/libvirt/pool/kubernetes"` | no |
| <a name="input_memory"></a> [memory](#input\_memory) | ram | `number` | `4096` | no |
| <a name="input_nodes"></a> [nodes](#input\_nodes) | List with the names of each node that will be created | `list(any)` | <pre>[<br/>  "edge01",<br/>  "edge02"<br/>]</pre> | no |
| <a name="input_pool"></a> [pool](#input\_pool) | Name of the pool that will be created | `string` | `"kubernetes"` | no |
| <a name="input_ssh_authorized_keys"></a> [ssh\_authorized\_keys](#input\_ssh\_authorized\_keys) | Public keys for cluster\_user; empty keeps the previous behaviour (no cloud-init user data) | `list(string)` | `[]` | no |
| <a name="input_vcpus"></a> [vcpus](#input\_vcpus) | vcpu | `number` | `2` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_domain"></a> [domain](#output\_domain) | n/a |
<!-- END_TF_DOCS -->
