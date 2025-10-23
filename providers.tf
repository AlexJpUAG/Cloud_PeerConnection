terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }
  required_version = ">= 1.5.0"
}

provider "aws" {
  region = var.default_region
}

provider "aws" {
  alias  = "region_b"
  region = var.region_b
}

provider "aws" {
  alias  = "account_b"
  region = var.account_b_region
  assume_role {
    role_arn = var.account_b_assume_role_arn
  }
}