terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 4.33.0"
    }
  }

  backend "s3" {
    bucket = "rx-terraform-state-bucket"
    key    = ".terraform/terraform.tfstate"
  }

}

provider "aws" {
  region = var.region

  default_tags {
    tags = {
      team        = "customer-data"
      environment = local.environment
      project     = "tf_infra"
      function    = "service"
      user-data   = false
      managed-by  = "terraform"
      repo-link   = "https://github.com/AkashKareliyaZn/terraform_config"
    }
  }
}

data "aws_availability_zones" "available" {}

provider "http" {}