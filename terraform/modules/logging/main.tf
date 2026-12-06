resource "oci_logging_log_group" "this" {
  compartment_id = var.compartment_ocid
  display_name   = "ci-jobs-log-group"
}

resource "oci_logging_log" "job_output" {
  display_name = "report-generator-output"
  log_group_id = oci_logging_log_group.this.id
  log_type     = "CUSTOM"

  configuration {
    compartment_id = var.compartment_ocid
    source {
      category    = "all"
      resource    = "ci-jobs-batch"
      service     = "custom.batchjob"
      source_type = "OCISERVICE"
    }
  }

  retention_duration = 30
}
