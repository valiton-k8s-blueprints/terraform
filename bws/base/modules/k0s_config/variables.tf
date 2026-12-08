variable "clustername" {
  description = "Name for the etcd cluster"
  type        = string
}

variable "controlplane_fixed_ips" {
  description = "list of controlplanes internal ips"
  type        = list(string)
}

variable "worker_user_data" {
  description = "User data for worker"
  type        = string
  default     = null
}

variable "controlplane_user_data" {
  description = "User data for controlplane"
  type        = string
  default     = null
}
