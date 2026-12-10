variable "k8s_distribution" {
  description = "Kubernetes distribution, one of 'talos', 'kubeone' or 'k0s'"
  type        = string
  validation {
    condition     = contains(["talos", "kubeone", "k0s"], var.k8s_distribution)
    error_message = "Valid values for k8s_distribution are talos and kubeone."
  }
}

variable "base_name" {
  description = "Name of your base infrastructure."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.base_name))
    error_message = "The base_name must only contain lowercase letters, numbers, and dashes."
  }
}

variable "os_public_network_name" {
  description = "Name of the Openstack public network"
  type        = string
}

variable "os_private_network_name" {
  description = "Name of the private network, will be prefixed with base_name"
  type        = string
}

variable "os_private_network_cidr" {
  description = "Private network CIDR, if empty a random CIDR will be chosen, 10.244.0.0/16 and 10.96.0.0/12 are used by Talos."
  type        = string
  default     = ""
}

variable "os_auth_url" {
  description = "Openstack keystone url"
  type        = string
}

variable "os_application_credential_id" {
  description = "Openstack application credentials ID"
  type        = string
}

variable "os_application_credential_secret" {
  description = "Openstack application credentials secret"
  type        = string
}

variable "os_region_name" {
  description = "Openstack region name"
  type        = string
  default     = ""
}

variable "os_token" {
  description = "Openstack authentication token"
  type        = string
}

variable "os_user_name" {
  description = "Openstack user name"
  type        = string
}

variable "talos_secrets" {
  description = "Object of secrets generated with talosctl gen secrets"
  type        = any
  default     = {}
}

variable "worker_instance_flavor" {
  description = "Instance flavor for worker nodes"
  type        = string
}

variable "worker_volume_type" {
  description = "Volume type for worker nodes"
  type        = string
}

variable "worker_volume_size" {
  description = "Size in GB of the disk of worker nodes"
  type        = number
}

variable "controlplane_instance_flavor" {
  description = "Instance flavor for controlplane nodes"
  type        = string
}

variable "controlplane_volume_type" {
  description = "Volume type for controlplane nodes"
  type        = string
}

variable "controlplane_volume_size" {
  description = "Size in GB of the disk of controlplane nodes"
  type        = number
}

variable "bastion_instance_flavor" {
  description = "Instance flavor for bastion node"
  type        = string
  default     = null
}

variable "bastion_volume_type" {
  description = "Volume type for bastion node"
  type        = string
  default     = null
}

variable "bastion_volume_size" {
  description = "Size in GB of the disk of the bastion node"
  type        = number
  default     = null
}

variable "image_name" {
  description = "Name of the instance image in your project"
  type        = string
}

variable "kube_api_external_ip" {
  description = "External floating IP to expose Kubernetes API"
  type        = string
}

variable "kube_api_external_port" {
  description = "Port to expose Kubernetes API"
  type        = number
}

variable "kubernetes_version" {
  description = "Kubernetes version"
  type        = string
}

variable "k0s_version" {
  description = "k0s version"
  type        = string
  default     = ""
}

variable "openstack_ccm_version" {
  description = "Openstack cloud controller mananger version"
  type        = string
  default     = ""
}

variable "worker_count" {
  description = "Number of worker nodes"
  type        = number
}

variable "controlplane_count" {
  description = "Number of controlplane nodes"
  type        = number
}

variable "pod_security_exemptions_namespaces" {
  description = "List of namespaces for pod security exemption"
  type        = list(string)
}

variable "ssh_public_key" {
  description = "SSH public key to access machines, should be added to ssh-agent"
  type        = string
  default     = null
}

variable "cluster_domain" {
  description = "Domain for the cluster internal DNS, usually cluster.local"
  default     = "cluster.local"
  type        = string
}

variable "cinder_csi_plugin_volume_type" {
  description = "Cinder csi plugin add-on configuration values"
  type        = string
  default     = ""
}

variable "availability_zone" {
  description = "Name of the availability zone"
  type        = string
  default     = ""
}

variable "min_dynamic_workers" {
  description = "Minimum number of dynamic workers"
  type        = number
  default     = 0
}

variable "max_dynamic_workers" {
  description = "Maximum number of dynamic workers"
  type        = number
  default     = 1
}

variable "ca_crt" {
  description = "CA certificate for the cluster"
  type        = string
  default     = ""
}

variable "ca_key" {
  description = "CA key for the cluster"
  type        = string
  default     = ""
}

variable "keystone_auth_port" {
  description = "Port of keystone auth"
  type        = number
}

variable "controlplane_user_data" {
  description = "User data to pass to controlplane instances"
  type        = string
  default     = null
}

variable "worker_user_data" {
  description = "User data to pass to worker instances"
  type        = string
  default     = null
}

variable "ssh_username" {
  description = "Username for ssh connection"
  type        = string
  default     = null
}

variable "update_server" {
  description = "Nebraska server url"
  type        = string
  default     = "https://public.update.flatcar-linux.net/v1/update/"
}

variable "controlplane_updates_group" {
  description = "Group for controlplanes for updates"
  type        = string
  default     = "stable"
}

variable "worker_updates_group" {
  description = "Group for workers for updates"
  type        = string
  default     = "stable"
}
