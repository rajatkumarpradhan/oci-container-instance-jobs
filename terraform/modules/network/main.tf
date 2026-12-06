resource "oci_core_vcn" "this" {
  compartment_id = var.compartment_ocid
  display_name   = "ci-jobs-vcn"
  cidr_blocks    = ["10.60.0.0/16"]
  dns_label      = "cijobs"
}

resource "oci_core_subnet" "private" {
  compartment_id             = var.compartment_ocid
  vcn_id                     = oci_core_vcn.this.id
  display_name               = "jobs-subnet"
  cidr_block                 = "10.60.1.0/24"
  prohibit_public_ip_on_vnic = true
  dns_label                  = "jobssubnet"
}
