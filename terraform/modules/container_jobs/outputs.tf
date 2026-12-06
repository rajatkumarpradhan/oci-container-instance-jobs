output "container_instance_id" {
  value = oci_container_instances_container_instance.batch.id
}

output "test_surface" {
  value = {
    restart_policy = oci_container_instances_container_instance.batch.container_restart_policy
    ocpus          = one([for s in oci_container_instances_container_instance.batch.shape_config : s.ocpus])
    memory_gb      = one([for s in oci_container_instances_container_instance.batch.shape_config : s.memory_in_gbs])
    no_public_ip   = one([for v in oci_container_instances_container_instance.batch.vnics : v.is_public_ip_assigned])
    image          = one([for c in oci_container_instances_container_instance.batch.containers : c.image_url])
  }
}
