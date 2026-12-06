module "network" {
  source           = "../../modules/network"
  compartment_ocid = var.compartment_ocid
}

module "registry" {
  source           = "../../modules/registry"
  compartment_ocid = var.compartment_ocid
}

module "container_jobs" {
  source              = "../../modules/container_jobs"
  compartment_ocid    = var.compartment_ocid
  subnet_id           = module.network.subnet_id
  image               = var.job_image
  availability_domain = var.availability_domain
}

module "logging" {
  source           = "../../modules/logging"
  compartment_ocid = var.compartment_ocid
}

module "iam" {
  source           = "../../modules/iam"
  compartment_ocid = var.compartment_ocid
  tenancy_ocid     = var.tenancy_ocid
}

module "monitoring" {
  source                = "../../modules/monitoring"
  compartment_ocid      = var.compartment_ocid
  alarm_email           = var.alarm_email
  container_instance_id = module.container_jobs.container_instance_id
}
