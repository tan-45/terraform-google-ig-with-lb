resource "google_compute_firewall" "allow_ssh" {
  for_each      = var.firewall
  name          = "ig-allow-${each.key}-${var.name}"
  network       = local.network
  direction     = "INGRESS"
  source_ranges = var.firewall.source_range
  target_tags   = var.firewall.target_tags
  allow {
    protocol = "tcp"
    ports = [
      each.value
    ]
  }
}

resource "google_compute_firewall" "allow_health_check" {
  for_each  = var.firewall
  name      = "ig-allow-health-check-${each.key}-${var.name}"
  network   = local.network
  direction = "INGRESS"
  source_ranges = [
    "130.211.0.0/22",
    "35.191.0.0/16"
  ]
  target_tags = var.firewall.target_tags
  allow {
    protocol = "tcp"
    ports = [
      each.value
    ]
  }
}