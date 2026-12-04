terraform {
  required_version = ">= 1.6"
  
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Proyecto = "AP7"
      Alumno   = var.student_name
      ManagedBy = "Terraform"
    }
  }
}

data "aws_caller_identity" "current" {}
