output "networks" {
  value = {
    fronthaul = docker_network.fronthaul.name
    midhaul   = docker_network.midhaul.name
  }
}
output "containers" {
  value = { ru = docker_container.ru[*].name
    du = docker_container.du.name
    cu = docker_container.cu.name
  }
}
output "grafana_url" {
  value = "http://localhost:3000"
}
