# resource "google_compute_network" "vpc_network" {
#   name                    = "terraform-vpc-${var.name}"
#   auto_create_subnetworks = false
# }

# resource "google_compute_subnetwork" "default_subnetwork" {
#   name          = "terraform-subnet-${var.name}"
#   ip_cidr_range = var.ip_cidr_range
#   region        = var.region
#   network       = google_compute_network.vpc_network.id
# }


resource "google_compute_network" "vpc_network" {
  count = var.required["network"] == true ? 1 : 0
  name                    = "terraform-vpc-${var.name}"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "default_subnetwork" {
  count = var.required["subnetwork"] == true ? 1 : 0
  name          = "terraform-subnet-${var.name}[0]"
  ip_cidr_range = var.ip_cidr_range
  region        = var.region
  network       = var.required["network"] == true ? google_compute_network.vpc_network[0].id : var.network_id
}