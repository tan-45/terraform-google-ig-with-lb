resource "google_compute_health_check" "ssh_health_check" {
  name                = "ssh-health-check-${var.name}"
  check_interval_sec  = 10
  timeout_sec         = 5
  healthy_threshold   = var.health_check_healthy_threshold
  unhealthy_threshold = var.health_check_unhealthy_threshold
  tcp_health_check {
    port = 22
  }
}
resource "google_compute_health_check" "http_health_check" {
  name                = "http-health-check-${var.name}"
  check_interval_sec  = 20
  timeout_sec         = 5
  healthy_threshold   = var.health_check_healthy_threshold
  unhealthy_threshold = var.health_check_unhealthy_threshold
  http_health_check {
    port         = 80
    request_path = "/healthz"
  }
}
 