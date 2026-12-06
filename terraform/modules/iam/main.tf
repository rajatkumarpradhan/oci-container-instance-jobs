resource "oci_identity_dynamic_group" "container_instances" {
  compartment_id = var.tenancy_ocid
  name           = "ci-jobs-instances"
  description    = "Container instances running batch jobs"
  matching_rule  = "ALL {resource.type = 'computecontainerinstance', resource.compartment.id = '${var.compartment_ocid}'}"
}

resource "oci_identity_policy" "jobs" {
  compartment_id = var.tenancy_ocid
  name           = "ci-jobs-policy"
  description    = "Least-privilege grants for batch job container instances"
  statements = [
    "allow dynamic-group ci-jobs-instances to write log-content in compartment id ${var.compartment_ocid}",
    "allow dynamic-group ci-jobs-instances to read repos in compartment id ${var.compartment_ocid}",
    "allow dynamic-group ci-jobs-instances to use metrics in compartment id ${var.compartment_ocid}",
  ]
}
