variable "default_region" {
  type    = string
  default = "us-east-1"
}

variable "region_b" {
  type    = string
  default = "us-west-2"
}

variable "account_b_region" {
  type    = string
  default = "us-east-2"
}

variable "account_b_assume_role_arn" {
  type    = string
  default = ""
}

variable "vpcs" {
  type = map(object({
    cidr_block = string
    name       = string
  }))
  default = {
    vpc_a = { cidr_block = "10.0.0.0/16" , name = "vpc-a" }
    vpc_b = { cidr_block = "10.1.0.0/16" , name = "vpc-b" }
  }
}

variable "create_same_region" {
  type    = bool
  default = true
}

variable "create_diff_region" {
  type    = bool
  default = true
}

variable "create_cross_account" {
  type    = bool
  default = true
}