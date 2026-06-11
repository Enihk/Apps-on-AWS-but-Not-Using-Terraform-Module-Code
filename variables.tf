variable "region" {
  description = "The region where the resources are created."
  default     = "ap-southeast-1"
}

variable "prefix" {
  description = "This prefix will be included in the name of most resources."
}

variable "vpc_cidr" {
  description = "The address space that is used by the virtual network. You can supply more than one address space. Changing this forces a new resource to be created."
  default     = "10.0.0.0/16"
}

variable "environment" {
  default     = "Programmatic"
  description = "target environment"
}


########## Variables for EC2 ########

variable "dashboard_type" {
  description = "The type of instance to start"
  type        = string
  default     = null
}

variable "public_cidr" {
  description = "CIDR of dashboard"
  default     = "10.0.1.0/24"
}
variable "private_cidr" {
  description = "CIDR of counting"
  default     = "10.0.1.0/24"
}

variable "counting_type" {
  description = "The type of instance to start"
  type        = string
  default     = null
}
