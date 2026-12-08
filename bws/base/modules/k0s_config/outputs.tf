output "controlplane_configs" {
  description = "Ignition config for each controlplane"
  value       = data.ct_config.controlplane_ignition
  sensitive   = true
}

output "worker_config" {
  description = "Ignition config for workers"
  value       = data.ct_config.worker_ignition
  sensitive   = true
}
