variable "aws_region" {
  type        = string
  description = "AWS Region"
  default     = "us-east-1"
}

variable "vpc_name" {
  type        = string
  description = "Name of the VPC (without the -vpc suffix)"
  default     = "insset-ccm"
}

variable "app_name" {
  type        = string
  description = "Name of the application"
  default     = "restaurant"
}

variable "monitoring_cidr" {
  type        = string
  description = "IP range allowed to reach Netdata"
  default     = "92.184.120.0/24"
}
