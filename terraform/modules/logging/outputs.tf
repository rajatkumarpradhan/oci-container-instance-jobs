output "log_id" {
  value = oci_logging_log.job_output.id
}

output "test_surface" {
  value = {
    log_type     = oci_logging_log.job_output.log_type
    retention_30 = oci_logging_log.job_output.retention_duration
  }
}
