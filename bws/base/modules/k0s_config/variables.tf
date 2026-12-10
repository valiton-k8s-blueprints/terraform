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
