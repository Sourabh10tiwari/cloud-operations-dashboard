variable "aws_region" {
  description = "AWS region for infrastructure deployment"
  type        = string
}

variable "project_name" {
  description = "Name of the Cloud Operations Dashboard project"
  type        = string
  default     = "cloudops"
}

variable "image_tag" {
  description = "Docker image tag to deploy from ECR"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID used by the ECS service"
  type        = string
}

variable "subnet_ids" {
  description = "Subnet IDs used by the ECS service"
  type        = list(string)
}

variable "allowed_ip" {
  description = "CIDR range allowed to access the dashboard"
  type        = string
}
