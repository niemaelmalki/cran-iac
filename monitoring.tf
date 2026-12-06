resource "docker_network" "monitoring" {
  name   = "${var.project_name}-monitoring"
  driver = "bridge"

  ipam_config {
    subnet  = "172.22.0.0/24"
    gateway = "172.22.0.1"
  }
}

resource "docker_image" "cadvisor" {
  name         = "gcr.io/cadvisor/cadvisor:v0.49.1"
  keep_locally = true
}

resource "docker_image" "prometheus" {
  name         = "prom/prometheus:v2.53.0"
  keep_locally = true
}

resource "docker_image" "grafana" {
  name         = "grafana/grafana:11.1.0"
  keep_locally = true
}

resource "docker_container" "cadvisor" {
  name       = "${var.project_name}-cadvisor"
  image      = docker_image.cadvisor.image_id
  privileged = true
  restart    = "unless-stopped"

  volumes {
    host_path      = "/"
    container_path = "/rootfs"
    read_only      = true
  }
  volumes {
    host_path      = "/var/run"
    container_path = "/var/run"
    read_only      = true
  }
  volumes {
    host_path      = "/sys"
    container_path = "/sys"
    read_only      = true
  }
  volumes {
    host_path      = "/var/lib/docker"
    container_path = "/var/lib/docker"
    read_only      = true
  }

  networks_advanced {
    name = docker_network.monitoring.name
  }
}

resource "docker_container" "prometheus" {
  name    = "${var.project_name}-prometheus"
  image   = docker_image.prometheus.image_id
  restart = "unless-stopped"

  volumes {
    host_path      = abspath("${path.module}/monitoring/prometheus.yml")
    container_path = "/etc/prometheus/prometheus.yml"
    read_only      = true
  }

  ports {
    internal = 9090
    external = 9090
  }

  networks_advanced {
    name = docker_network.monitoring.name
  }

  depends_on = [docker_container.cadvisor]
}

resource "docker_container" "grafana" {
  name    = "${var.project_name}-grafana"
  image   = docker_image.grafana.image_id
  restart = "unless-stopped"

  volumes {
    host_path      = abspath("${path.module}/monitoring/grafana/datasources.yml")
    container_path = "/etc/grafana/provisioning/datasources/datasources.yml"
    read_only      = true
  }

  ports {
    internal = 3000
    external = 3000
  }

  networks_advanced {
    name = docker_network.monitoring.name
  }

  depends_on = [docker_container.prometheus]
}
