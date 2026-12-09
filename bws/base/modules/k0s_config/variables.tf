variable "controlplane_count" {
  description = "number of controlplanes"
  type        = number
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
