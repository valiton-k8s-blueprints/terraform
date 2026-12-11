locals {
  controlplane_configs = [
    for i in range(0, var.controlplane_count) :
    templatefile(
      "${path.module}/templates/controlplane_butane_yaml.tftpl",
      {
        window                     = "0${1 + floor(i / 2)}:${i % 2 == 0 ? "00" : "30"}"
        update_server              = var.update_server
        controlplane_updates_group = var.controlplane_updates_group
      }
    )
  ]
  worker_config = templatefile(
    "${path.module}/templates/worker_butane_yaml.tftpl",
    {
      update_server        = var.update_server
      worker_updates_group = var.worker_updates_group
    }
  )
}

data "ct_config" "worker_ignition" {
  strict  = true
  content = local.worker_config

  snippets = var.worker_user_data != null ? [
    var.worker_user_data
  ] : []
}

data "ct_config" "controlplane_ignition" {
  count   = var.controlplane_count
  strict  = true
  content = local.controlplane_configs[count.index]

  snippets = var.controlplane_user_data != null ? [
    var.controlplane_user_data
  ] : []
}
