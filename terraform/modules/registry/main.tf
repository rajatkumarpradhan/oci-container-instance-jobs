resource "oci_artifacts_container_repository" "job" {
  compartment_id = var.compartment_ocid
  display_name   = "jobs/report-generator"
  is_immutable   = false
  is_public      = false
}
