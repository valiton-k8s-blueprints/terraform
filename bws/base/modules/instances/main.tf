data "openstack_images_image_v2" "image" {
  name        = var.image_name
  most_recent = true
}

data "openstack_compute_flavor_v2" "worker_flavor" {
  name = var.worker_instance_flavor
}

data "openstack_compute_flavor_v2" "controlplane_flavor" {
  name = var.controlplane_instance_flavor
}

data "ct_config" "worker_ignition" {
  count   = var.provisioning_format == "ignition" && var.worker_user_data != null ? 1 : 0
  strict  = true
  content = var.worker_user_data
}

data "ct_config" "controlplane_ignition" {
  count   = var.provisioning_format == "ignition" && var.controlplane_user_data != null ? 1 : 0
  strict  = true
  content = var.controlplane_user_data
}

locals {
  worker_user_data       = var.provisioning_format == "ignition" && var.worker_user_data != null ? data.ct_config.worker_ignition[0].rendered : var.worker_user_data
  controlplane_user_data = var.provisioning_format == "ignition" && var.controlplane_user_data  != null ? data.ct_config.controlplane_ignition[0].rendered : var.controlplane_user_data
}

resource "openstack_compute_instance_v2" "worker" {
  count = var.worker_count

  name              = "${var.name_prefix}-worker-${count.index}"
  availability_zone = var.availability_zone
  flavor_id         = data.openstack_compute_flavor_v2.worker_flavor.id
  user_data         = local.worker_user_data
  key_pair          = var.keypair_name

  block_device {
    uuid                  = data.openstack_images_image_v2.image.id
    source_type           = "image"
    volume_size           = var.worker_volume_size
    boot_index            = 0
    destination_type      = "volume"
    volume_type           = var.worker_volume_type
    delete_on_termination = true
  }

  network {
    port = var.worker_port_id[count.index]
  }

  lifecycle {
    ignore_changes = [user_data]
  }
}

resource "openstack_compute_instance_v2" "controlplane" {
  count = var.controlplane_count

  name              = "${var.name_prefix}-controlplane-${count.index}"
  availability_zone = var.availability_zone
  flavor_id         = data.openstack_compute_flavor_v2.controlplane_flavor.id
  user_data         = local.controlplane_user_data
  key_pair          = var.keypair_name

  block_device {
    uuid                  = data.openstack_images_image_v2.image.id
    source_type           = "image"
    volume_size           = var.controlplane_volume_size
    boot_index            = 0
    destination_type      = "volume"
    volume_type           = var.controlplane_volume_type
    delete_on_termination = true
  }

  network {
    port = var.controlplane_port_id[count.index]
  }

  lifecycle {
    ignore_changes = [user_data]
  }
}
