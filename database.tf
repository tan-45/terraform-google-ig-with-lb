resource "google_project_service" "service" {
  for_each = toset([
    "sqladmin.googleapis.com",
    "secretmanager.googleapis.com"
  ])
  project            = data.google_project.current.project_id
  service            = each.value
  disable_on_destroy = false
}

resource "google_sql_database_instance" "postgres" {
  name                = "pg-demo-${var.name}"
  database_version    = var.database_version
  deletion_protection = var.ENVIRONMENT == "PRODUCTION" ? true : false

  settings {
    edition           = "ENTERPRISE"
    tier              = var.database_tier
    availability_type = "ZONAL"

    disk_type = "PD_SSD"
    disk_size = 10

    disk_autoresize = var.ENVIRONMENT == "PRODUCTION" ? true : false

    backup_configuration {
      enabled = var.ENVIRONMENT == "PRODUCTION" ? true : false
    }

    ip_configuration {
      ipv4_enabled = true
    }
  }
  depends_on = [
    google_project_service.service["sqladmin.googleapis.com"]
  ]
}

resource "google_sql_database" "demo" {
  name      = var.database_name
  instance  = google_sql_database_instance.postgres.name
  charset   = "UTF8"
  collation = "en_US.UTF8"
}

resource "random_password" "db_password" {
  length           = 32
  special          = true
  upper            = true
  lower            = true
  numeric          = true
  min_lower        = 1
  min_upper        = 1
  min_numeric      = 2
  min_special      = 1
  override_special = "_-!#^"
}

resource "google_secret_manager_secret" "db_password" {
  secret_id = "ig-${var.name}-db-password"
  replication {
    auto {}
  }
  depends_on = [
    google_project_service.service["secretmanager.googleapis.com"]
  ]
}
resource "google_secret_manager_secret_version" "db_password" {
  secret                 = google_secret_manager_secret.db_password.id
  secret_data_wo         = random_password.db_password.result
  secret_data_wo_version = 1
}

resource "google_sql_user" "db_user" {
  name                = var.database_user
  instance            = google_sql_database_instance.postgres.name
  password_wo         = random_password.db_password.result
  password_wo_version = 1
}