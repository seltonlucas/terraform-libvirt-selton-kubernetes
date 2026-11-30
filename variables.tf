variable "pool" {
  type        = string
  default     = "kubernetes"
  description = "Name of the pool that will be created"
}

variable "libvirt_disk_path" {
  type        = string
  default     = "/var/lib/libvirt/pool/kubernetes"
  description = "Path to libvirt the pool"
}

variable "nodes" {
  type        = list(any)
  default     = ["edge01", "edge02"]
  description = "List with the names of each node that will be created"
}

variable "img" {
  type        = string
  default     = "https://cloud-images.ubuntu.com/jammy/current/jammy-server-cloudimg-amd64.img"
  description = "Path to the image that will be used"
}

variable "memory" {
  type        = number
  default     = 4096
  description = "ram"
}

variable "vcpus" {
  type        = number
  default     = 2
  description = "vcpu"
}

variable "cluster_user" {
  type        = string
  default     = "packer"
  description = "Login user created by cloud-init when ssh_authorized_keys is not empty"

  validation {
    condition     = can(regex("^[a-z_][a-z0-9_-]{0,31}$", var.cluster_user))
    error_message = "cluster_user must be a valid Linux user name."
  }
}

variable "ssh_authorized_keys" {
  type        = list(string)
  default     = []
  description = "Public keys for cluster_user; empty keeps the previous behaviour (no cloud-init user data)"
}
