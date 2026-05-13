variable "region" {
  type        = string
  description = "AWS Region"
  default     = "ap-south-1"
}

variable "cluster-name" {
  default = "terraform-eks-demo"
  type    = string
}


variable "access_key" {
  default = ""
  type    = string
}


variable "secret_key" {
  default = ""
  type    = string
}