locals {
  controlplane_configs = [
    for i in range(0, var.controlplane_count) :
    templatefile(
      "${path.module}/templates/controlplane_butane_yaml.tftpl",
      {
        window = "0${1 + floor(i / 2)}:${i % 2 == 0 ? "00" : "30"}"
      }
    )
  ]
  worker_config = templatefile("${path.module}/templates/worker_butane_yaml.tftpl", {})
}

data "ct_config" "worker_ignition" {
  strict  = true
  content = local.worker_config

  snippets = var.worker_user_data != null ? [
    var.worker_user_data
  ] : []
}

data "ct_config" "controlplane_ignition" {
  count   = length(var.controlplane_count)
  strict  = true
  content = local.controlplane_configs[count.index]

  snippets = var.controlplane_user_data != null ? [
    var.controlplane_user_data
  ] : []
}
