terraform {
  required_version = ">= 1.3.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region  = var.region
  profile = var.aws_profile

  default_tags {
    tags = {
      Project   = var.project_name
      ManagedBy = "terraform"
    }
  }
}

# Guardrail: refuse to run unless the selected workspace matches the profile and
# region, so you can't accidentally apply to the wrong account/region.
module "errorcheck_valid" {
  source  = "rhythmictech/errorcheck/terraform"
  version = "~> 1.2.2"

  assert        = terraform.workspace == "${var.aws_profile}-${var.region}"
  error_message = "Your workspace doesn't match the aws_profile and region."
}
