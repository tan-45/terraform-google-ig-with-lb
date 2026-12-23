resource "google_service_account" "app_sa" {
  account_id   = "ig-${var.name}-app"
  display_name = "Instance Group Service account for ${var.name}"
}

resource "google_project_iam_member" "cloudsql_client" {
  project = data.google_project.current.project_id
  role    = "roles/cloudsql.client"
  member  = "serviceAccount:${google_service_account.app_sa.email}"
}

resource "google_secret_manager_secret_iam_member" "db_secret_accessor" {
  project   = data.google_project.current.project_id
  secret_id = google_secret_manager_secret.db_password.secret_id
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${google_service_account.app_sa.email}"
}