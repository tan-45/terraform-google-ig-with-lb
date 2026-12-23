# data "google_compute_network" "terraform_vpc_kul" {
#   name = "terraform-vpc-kul"
# }

# data "google_compute_subnetwork" "central1" {
#   name = element(
#     [
#       for subnet in data.google_compute_network.terraform_vpc_kul.subnetworks_self_links :
#       split("/", subnet)[10]
#       if split("/", subnet)[8] == "us-central1"
#     ], 0
#   )
# }


data "google_compute_zones" "available" {
  region = "us-central1"
  status = "UP"
}


data "google_project" "current" {}