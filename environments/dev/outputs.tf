output "ssh_bastion" {
  value = "ssh -i ~/.ssh/id_rsa ubuntu@${module.bastion.public_ip}"
}

output "ssh_nginx_via_bastion" {
  value = "ssh -J ubuntu@${module.bastion.public_ip} ubuntu@${module.nginx_server.private_ip}"
}

output "grafana_public_url" {
  value = "http://${module.grafana_server.public_ip}:3000"
}

output "nginx_public_url" {
  value = "http://${module.nginx_server.public_ip}"
}