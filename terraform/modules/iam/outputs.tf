output "dynamic_group_id" {
  value = oci_identity_dynamic_group.container_instances.id
}

output "test_surface" {
  value = {
    statements = length(oci_identity_policy.jobs.statements)
    scoped     = alltrue([for s in oci_identity_policy.jobs.statements : can(regex("ci-jobs-instances", s))])
    match_ci   = can(regex("computecontainerinstance", oci_identity_dynamic_group.container_instances.matching_rule))
  }
}
