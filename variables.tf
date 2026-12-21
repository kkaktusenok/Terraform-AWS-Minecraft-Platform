variable "region" { type = string }
variable "profile" { type = string }
variable "project" {
  type    = string
  default = "minecraft"
}
variable "instance_type" {
  type    = string
  default = "t3.medium"
}

variable "ami_id" {
  type        = string
  description = "Golden AMI built by Packer. Changing it replaces the server and its world."
  default     = "ami-073547175b8ce1fd9"
}

variable "ssh_allowed_cidr" {
  type        = string
  description = "CIDR allowed to use SSH. Defaults to the current public IPv4 of this machine."
  default     = null
}
