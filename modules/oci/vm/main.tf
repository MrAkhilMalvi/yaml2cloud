data "oci_identity_availability_domains" "this" {
  compartment_id = var.compartment_id
}
data "oci_core_images" "this" {
  compartment_id   = var.compartment_id
  operating_system = "Oracle Linux"
  shape            = var.shape
  sort_by          = "TIMECREATED"
  sort_order       = "DESC"
}
resource "oci_core_instance" "this" {
  compartment_id      = var.compartment_id
  availability_domain = data.oci_identity_availability_domains.this.availability_domains[0].name
  display_name        = var.name
  shape               = var.shape
  shape_config {
    ocpus         = var.ocpus
    memory_in_gbs = var.memory_gb
  }
  source_details {
    source_type = "image"
    source_id   = data.oci_core_images.this.images[0].id
  }
  create_vnic_details {
    subnet_id        = var.subnet_id
    assign_public_ip = true
  }
  metadata = {
    ssh_authorized_keys = var.ssh_public_key
  }
}
