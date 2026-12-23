resource "google_compute_global_address" "lb_ip" {
  count        = var.required["loadbalancer"] == true ? 1 : 0
  name         = "lb-ip-${var.name}"
  project      = data.google_project.current.name
  address_type = "EXTERNAL"
  ip_version   = "IPV4"
  description  = "Static IP for Sample app Load Balancer"
}

resource "google_compute_backend_service" "demo_app" {
  count                 = var.required["loadbalancer"] == true ? 1 : 0
  name                  = "demo-app-${var.name}"
  project               = data.google_project.current.name
  protocol              = "HTTP"
  port_name             = "http"
  load_balancing_scheme = "EXTERNAL_MANAGED"
  health_checks = [
    google_compute_health_check.http_health_check.id
  ]
  timeout_sec                     = 30
  connection_draining_timeout_sec = 300

  backend {
    group           = google_compute_region_instance_group_manager.ig.instance_group
    balancing_mode  = "UTILIZATION"
    capacity_scaler = 1.0
  }

  log_config {
    enable      = true
    sample_rate = 1.0
  }
}

resource "google_compute_url_map" "app_url" {
  count           = var.required["loadbalancer"] == true ? 1 : 0
  name            = "app-url-${var.name}"
  default_service = google_compute_backend_service.demo_app[0].id
}

resource "google_compute_target_http_proxy" "app_proxy" {
  count   = var.required["loadbalancer"] == true ? 1 : 0
  name    = "app-proxy-${var.name}"
  url_map = google_compute_url_map.app_url[0].id
}

resource "google_compute_global_forwarding_rule" "app_forwarding" {
  count                 = var.required["loadbalancer"] == true ? 1 : 0
  name                  = "app-forwarding-${var.name}"
  target                = google_compute_target_http_proxy.app_proxy[0].id
  ip_address            = google_compute_global_address.lb_ip[0].id
  port_range            = var.named_port["port"]
  ip_protocol           = "TCP"
  load_balancing_scheme = "EXTERNAL_MANAGED"
  network_tier          = "PREMIUM"
}

output "load_balancer_ip" {
  value = var.required["loadbalancer"] == true ? google_compute_global_address.lb_ip[0].address : null
}

output "APP_URL" {
  value = var.required["loadbalancer"] == true ? "http://${google_compute_global_address.lb_ip[0].address}" : null
}
 





