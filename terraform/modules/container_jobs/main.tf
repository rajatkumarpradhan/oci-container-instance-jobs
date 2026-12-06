resource "oci_container_instances_container_instance" "batch" {
  compartment_id           = var.compartment_ocid
  availability_domain      = var.availability_domain
  display_name             = "report-generator"
  shape                    = "CI.Standard.E4.Flex"
  container_restart_policy = "NEVER"

  shape_config {
    ocpus         = 1
    memory_in_gbs = 4
  }

  vnics {
    subnet_id             = var.subnet_id
    is_public_ip_assigned = false
    display_name          = "job-vnic"
  }

  containers {
    display_name = "report-generator"
    image_url    = var.image
    command      = ["python", "generate_report.py"]
    environment_variables = {
      "OUTPUT_FORMAT" = "parquet"
      "LOG_LEVEL"     = "info"
    }
    resource_config {
      vcpus_limit         = 1
      memory_limit_in_gbs = 4
    }
  }

  graceful_shutdown_timeout_in_seconds = 30

  freeform_tags = {
    project = "oci-container-instance-jobs"
  }
}
