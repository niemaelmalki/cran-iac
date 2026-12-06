terraform {
  required_version = ">= 1.5"
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}
provider "docker" {
  host = "unix:///var/run/docker.sock"
}
locals {
  apps_dir = abspath("${path.module}/apps")
  tags = {
    project = var.project_name
    managed = "terraform"
    env     = "lab"
  }
}
# ---------- Réseaux ----------
resource "docker_network" "fronthaul" {
  name   = "cran-fronthaul"
  driver = "bridge"

  ipam_config {
    subnet  = "172.20.0.0/24"
    gateway = "172.20.0.1"
  }
}

resource "docker_network" "midhaul" {
  name   = "cran-midhaul"
  driver = "bridge"

  ipam_config {
    subnet  = "172.21.0.0/24"
    gateway = "172.21.0.1"
  }
}
# ---------- Image ----------
resource "docker_image" "python" {
  name         = var.python_image
  keep_locally = true
}

resource "docker_container" "cu" {
  name        = "${var.project_name}-cu"
  image       = docker_image.python.image_id
  command     = ["python", "-u", "/app/cu.py"]
  memory      = var.memory_mb
  memory_swap = var.memory_mb * 2
  restart     = "on-failure"
  volumes {
    host_path      = local.apps_dir
    container_path = "/app"
    read_only      = true
  }
  healthcheck {
    test = [
      "CMD", "python", "-c",
      "import socket; socket.create_connection(('localhost', 8080), 2)"
    ]
    interval = "10s"
    timeout  = "3s"
    retries  = 3
  }
  dynamic "labels" {
    for_each = merge(local.tags, { role = "cu" })
    content {
      label = labels.key
      value = labels.value
    }
  }
  networks_advanced {
    name = docker_network.midhaul.name
  }
}
# ---------- DU (connectée aux 2 réseaux) ----------
resource "docker_container" "du" {
  name        = "${var.project_name}-du"
  image       = docker_image.python.image_id
  command     = ["python", "-u", "/app/du.py"]
  memory      = var.memory_mb
  memory_swap = var.memory_mb * 2
  restart     = "on-failure"
  env         = ["CU_HOST=${docker_container.cu.name}"]
  volumes {
    host_path      = local.apps_dir
    container_path = "/app"
    read_only      = true
  }
  healthcheck {
    test = [
      "CMD", "python", "-c",
      "import socket; socket.create_connection(('localhost', 8080), 2)"
    ]
    interval = "10s"
    timeout  = "3s"
    retries  = 3
  }
  dynamic "labels" {
    for_each = merge(local.tags, { role = "du" })
    content {
      label = labels.key
      value = labels.value
    }
  }
  networks_advanced {
    name = docker_network.fronthaul.name
  }
  networks_advanced {
    name = docker_network.midhaul.name
  }
}
# ---------- RU ----------
resource "docker_container" "ru" {
  count       = var.ru_count
  name        = "${var.project_name}-ru-${count.index + 1}"
  image       = docker_image.python.image_id
  command     = ["python", "-u", "/app/ru.py"]
  memory      = var.memory_mb
  memory_swap = var.memory_mb * 2
  restart     = "on-failure"
  env = [
    "RU_ID=RU${count.index + 1}",
    "DU_HOST=${docker_container.du.name}",
  ]
  volumes {
    host_path      = local.apps_dir
    container_path = "/app"
    read_only      = true
  }
  dynamic "labels" {
    for_each = merge(local.tags, { role = "ru" })
    content {
      label = labels.key
      value = labels.value
    }
  }
  networks_advanced {
    name = docker_network.fronthaul.name
  }
}
