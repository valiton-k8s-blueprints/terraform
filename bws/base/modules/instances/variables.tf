variable "name_prefix" {
  description = "Prefix to add to names of created resources"
  type        = string
}

variable "availability_zone" {
  description = "Availability zone for the instance"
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

variable "image_name" {
  description = "Name of the image for the machines"
  type        = string
}

variable "worker_instance_flavor" {
  description = "Instance flavor for workers"
  type        = string
}

variable "worker_volume_type" {
  description = "Volume type for workers"
  type        = string
}

variable "worker_volume_size" {
  description = "Volume size for workers in GB"
  type        = number
}

variable "worker_port_id" {
  description = "Worker port ids list"
  type        = list(string)
}

variable "worker_user_data" {
  description = "User data for worker"
  type        = list(string)
  default     = null
}

variable "controlplane_instance_flavor" {
  description = "Instance flavor for controlplane"
  type        = string
}

variable "controlplane_volume_type" {
  description = "Volume type for controlplan"
  type        = string
}

variable "controlplane_volume_size" {
  description = "Volume size for controlplane in GB"
  type        = number
}

variable "controlplane_port_id" {
  description = "Controlplane port ids list"
  type        = list(string)
}

variable "controlplane_user_data" {
  description = "User data for controlpanes"
  type        = list(string)
  default     = null
}

variable "keypair_name" {
  description = "Name of existing SSH key pair"
  type        = string
}

variable "provisioning_format" {
  description = "Format of the provisioning of the machines created, either cloud-init or ignition"
  type        = string
  default     = "cloud-init"
  validation {
    condition     = contains(["cloud-init", "ignition"], var.provisioning_format)
    error_message = "Valid values for provisioning_format are cloud-init or ignition"
  }
}
