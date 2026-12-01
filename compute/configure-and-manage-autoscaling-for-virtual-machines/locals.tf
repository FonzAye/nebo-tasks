locals {
  config = jsondecode(file("${path.root}/config/config.json"))

  networks_by_name = merge(
    { for n in local.config.networks : n.name => n.cidr },
    { admin = var.allowed_cidr }
  )
}
