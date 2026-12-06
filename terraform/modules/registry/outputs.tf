output "repository_id" {
  value = oci_artifacts_container_repository.job.id
}

output "test_surface" {
  value = {
    is_public = oci_artifacts_container_repository.job.is_public
  }
}
