
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  backend "s3" {}

}

provider "aws" {
  region = var.aws_region
}

module "ecr" {
  source = "./modules/ecr"
}

module "iam" {
  source = "./modules/iam"
}

module "ecs" {
  source = "./modules/ecs"

  aws_region         = var.aws_region
  container_image    = "${module.ecr.repository_url}:${var.image_tag}"
  vpc_id             = var.vpc_id
  subnet_ids         = var.subnet_ids
  allowed_ip         = var.allowed_ip
  execution_role_arn = module.iam.ecs_execution_role_arn
  task_role_arn      = module.iam.ecs_task_role_arn
}