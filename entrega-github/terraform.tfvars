ssh_public_key_file = "~/.ssh/id_ed25519.pub"

ssh_private_key_file = "~/.ssh/id_ed25519"

image_source_path = "~/Downloads/ubuntu-26.04-minimal-cloudimg-amd64.img"

vms = {
    
    "proxy" = {vcpu = 1, memory = 512}
    "aplicacao" = {vcpu = 1, memory = 512}
    "banco" = {vcpu = 1, memory = 1024}
}
