output "cluster_health" {
  value = null_resource.wait_for_k8s_keystone
}

output "k0s_config" {
  value = local.k0s_config
}
