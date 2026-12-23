resource "google_compute_region_instance_group_manager" "ig" {
  name                             = "ig-${var.name}"
  base_instance_name               = "ig-${var.name}"
  distribution_policy_target_shape = "BALANCED"
  version {
    instance_template = google_compute_instance_template.ig_template.id
  }
  auto_healing_policies {
    health_check      = google_compute_health_check.http_health_check.id
    initial_delay_sec = 900
  }
  distribution_policy_zones = data.google_compute_zones.available.names
  update_policy {
    type                         = "PROACTIVE"
    minimal_action               = "REFRESH"
    instance_redistribution_type = "NONE"
    max_unavailable_fixed        = local.zones_count
    max_surge_fixed              = 0
  }
  named_port {
    name = var.named_port["name"]
    port = var.named_port["port"]
  }
}