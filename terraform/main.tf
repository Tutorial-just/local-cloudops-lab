resource "docker_network" "cloudops" {
  name   = "${var.project_name}-network"
  driver = "bridge"
}

resource "docker_image" "managed_node" {
  name         = "${var.project_name}-managed-node:latest"
  keep_locally = true

  build {
    context    = "${path.module}/../docker/managed-node"
    dockerfile = "Dockerfile"
  }
}

resource "docker_container" "web_01" {
  name    = "${var.project_name}-web-01"
  image   = docker_image.managed_node.image_id
  restart = "unless-stopped"

  command = [
    "sleep",
    "infinity"
  ]

  networks_advanced {
    name = docker_network.cloudops.name
  }

  ports {
    internal = 80
    external = 8081
    ip       = "127.0.0.1"
  }
}

resource "docker_container" "web_02" {
  name    = "${var.project_name}-web-02"
  image   = docker_image.managed_node.image_id
  restart = "unless-stopped"

  command = [
    "sleep",
    "infinity"
  ]

  networks_advanced {
    name = docker_network.cloudops.name
  }

  ports {
    internal = 80
    external = 8082
    ip       = "127.0.0.1"
  }
}
