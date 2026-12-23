resource "google_compute_instance_template" "ig_template" {
  name_prefix  = "ig-template-${var.name}-"
  machine_type = var.machine_type
  tags         = var.ig_template_tags
  network_interface {
    subnetwork = var.required["subnetwork"] == true ? google_compute_subnetwork.default_subnetwork[0].self_link : var.subnetwork_selflink
    access_config {}
  }
  metadata = {
    ssh-keys = local.ssh-keys
  }
  service_account {
    email = google_service_account.app_sa.email
    scopes = [
      "cloud-platform"
    ]
  }
  metadata_startup_script = templatefile(
    "${path.module}/startup.sh.tftpl",
    {
      app_py_b64               = filebase64("${path.module}/app.py")
      index_html_b64           = filebase64("${path.module}/templates/index.html")
      db_user                  = google_sql_user.db_user.name
      db_name                  = google_sql_database.demo.name
      db_secret_version        = "${google_secret_manager_secret.db_password.id}/versions/latest"
      instance_connection_name = google_sql_database_instance.postgres.connection_name
      cloud_sql_proxy_version  = "2.18.2"
    }
  )
  disk {
    source_image = "projects/ubuntu-os-cloud/global/images/family/ubuntu-2404-lts-amd64"
    auto_delete  = var.ENVIRONMENT == "PRODUCTION" ? false : true
    boot         = true
    disk_size_gb = var.ig_template_disk_size
  }
  lifecycle {
    create_before_destroy = true
  }
}