variable "ssh_public_key_file" {
  description = "Path to the SSH public key to be added to the authorized_keys"
  type        = string
}

variable "ssh_private_key_file" {
  description = "Path to the SSH private key for SSH connection"
  type = string
}

variable "image_source_path" {
  description = "Path to the cloud image"
  type        = string
  default     = "~/Downloads/noble-server-cloudimg-amd64.img"
}




variable "net_domain" {
  description = "The network domain"
  type = string
  default = "local"
}

variable "net_address" {
  description = "The network address and its prefix"
  type = string
  default = "10.10.20.0/24"
}

variable "vms" {
  description = "Map of VMs to provision"
  type = map(object({
    vcpu = number
    memory = number # in MiB
  }))
  default = {
    "web01" = {vcpu = 1, memory = 512}
    "web02" = {vcpu = 2, memory = 1024}
  }
}
