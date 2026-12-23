locals {
  network     = var.required["network"] == true ? google_compute_network.vpc_network[0].name : var.network_name
  ssh-keys    = "${var.ssh_user}:${tls_private_key.keypair.public_key_openssh}"
  zones_count = length(data.google_compute_zones.available.names)
}