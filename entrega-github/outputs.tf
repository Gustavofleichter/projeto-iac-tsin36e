output "ip_address" {
  value = {
    for k, v in libvirt_domain.domain-ubuntu : k => v.network_interface[0].addresses[0]
  }
}

output "url_aplicacao_via_proxy" {
  value = "http://${libvirt_domain.domain-ubuntu["proxy"].network_interface[0].addresses[0]}"
}
