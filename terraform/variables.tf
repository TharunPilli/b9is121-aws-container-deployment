variable "aws_region" {
  default = "eu-west-1"
}

variable "key_name" {
  default = "b9is121-key"
}

variable "ssh_cidr" {
  description = "Your public IP address in CIDR format, for example 103.25.10.12/32"
  type        = string
}
