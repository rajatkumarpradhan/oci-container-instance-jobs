mock_provider "oci" {}

variables {
  region              = "ap-mumbai-1"
  tenancy_ocid        = "ocid1.tenancy.oc1..tftest"
  compartment_ocid    = "ocid1.compartment.oc1..tftest"
  alarm_email         = "tftest@example.com"
  availability_domain = "ABCD:AP-MUMBAI-1-AD-1"
  job_image           = "bom.ocir.io/tftestns/jobs/report-generator:1.0.0"
}

run "batch_restart_policy_never" {
  command = plan
  assert {
    condition     = module.container_jobs.test_surface.restart_policy == "NEVER"
    error_message = "batch jobs must not restart in a loop"
  }
}

run "small_shape" {
  command = plan
  assert {
    condition     = tonumber(module.container_jobs.test_surface.ocpus) == 1 && tonumber(module.container_jobs.test_surface.memory_gb) <= 4
    error_message = "job shape must stay at 1 OCPU / <=4 GB"
  }
}

run "no_public_ip" {
  command = plan
  assert {
    condition     = module.container_jobs.test_surface.no_public_ip == false && module.network.test_surface.private_subnet
    error_message = "job vnic must not get a public IP and subnet must be private"
  }
}

run "image_from_ocir" {
  command = plan
  assert {
    condition     = can(regex("ocir.io", module.container_jobs.test_surface.image))
    error_message = "job image must come from OCIR"
  }
}

run "repo_is_private" {
  command = plan
  assert {
    condition     = module.registry.test_surface.is_public == false
    error_message = "OCIR repo must be private"
  }
}

run "custom_log_30d" {
  command = plan
  assert {
    condition     = module.logging.test_surface.log_type == "CUSTOM" && tonumber(module.logging.test_surface.retention_30) == 30
    error_message = "job log must be CUSTOM with 30-day retention"
  }
}

run "iam_scoped_to_container_instances" {
  command = plan
  assert {
    condition     = tonumber(module.iam.test_surface.statements) == 3 && module.iam.test_surface.scoped && module.iam.test_surface.match_ci
    error_message = "IAM policy must hold three statements scoped to the container instance dynamic group"
  }
}

run "alarm_wired" {
  command = apply
  assert {
    condition     = module.monitoring.test_surface.severity == "CRITICAL" && module.monitoring.test_surface.namespace == "oci_computecontainerinstance" && module.monitoring.test_surface.enabled
    error_message = "alarm must be CRITICAL on oci_computecontainerinstance and enabled"
  }
  assert {
    condition     = module.monitoring.test_surface.dest_is_topic
    error_message = "alarm destination must be the ONS topic"
  }
}
