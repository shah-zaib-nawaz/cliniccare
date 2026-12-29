terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 6.0"
    }
    google-beta = {
      source  = "hashicorp/google-beta"
      version = "~> 6.0"
    }
  }
}

provider "google" {
  project = "cliniccare-f73a2"
}

provider "google-beta" {
  project               = "cliniccare-f73a2"
  user_project_override = true
  billing_project       = "cliniccare-f73a2"
}

# 1. Enable required Google Cloud / Firebase APIs
resource "google_project_service" "apis" {
  for_each = toset([
    "firebase.googleapis.com",
    "firestore.googleapis.com",
  ])
  project            = "cliniccare-f73a2"
  service            = each.value
  disable_on_destroy = false
}

# 2. Enable Firebase on the project
resource "google_firebase_project" "default" {
  provider   = google-beta
  project    = "cliniccare-f73a2"
  depends_on = [google_project_service.apis]
}

# 3. Register Android App (matches applicationId in android/app/build.gradle.kts)
resource "google_firebase_android_app" "android_app" {
  provider     = google-beta
  project      = google_firebase_project.default.project
  display_name = "ClinicCare Android App"
  package_name = "com.cliniccare.app"
}

# 4. Provision Cloud Firestore (default) database (Spark-compatible)
resource "google_firestore_database" "database" {
  provider    = google-beta
  project     = google_firebase_project.default.project
  name        = "(default)"
  location_id = "nam5"
  type        = "FIRESTORE_NATIVE"
  depends_on  = [google_firebase_project.default]
}
