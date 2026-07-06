output "network_name" {
  description = "Docker network created by Terraform"
  value       = docker_network.cloudops.name
}

output "web_01_name" {
  description = "Name of the first web container"
  value       = docker_container.web_01.name
}

output "web_02_name" {
  description = "Name of the second web container"
  value       = docker_container.web_02.name
}

output "web_urls" {
  description = "Local URLs exposed by the web containers"
  value = [
    "http://localhost:8081",
    "http://localhost:8082"
  ]
}
