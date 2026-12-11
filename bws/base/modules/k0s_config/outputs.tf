output "controlplane_configs" {
  description = "Ignition config for each controlplane"
  value       = [for i in data.ct_config.controlplane_ignition : i.rendered]
  sensitive   = true
}

output "worker_config" {
  description = "Ignition config for workers"
  value       = data.ct_config.worker_ignition.rendered
  sensitive   = true
}
