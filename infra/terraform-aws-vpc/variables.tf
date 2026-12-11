variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "vpc_cidr" {
  type        = string
  default     = "172.20.0.0/16"
  description = "CIDR block for the VPC"
}

variable "vpc_name" {
  type        = string
  description = "Name of the VPC"

}

variable "azs" {
  type        = list(string)
  default     = ["a", "b", "c"]
  description = "Availability Zones for the VPC"
}
