variable "aws_region" {
  description = "AWS region for infrastructure deployment"
  type        = string
  default     = "ap-southeast-2"
}

variable "project_name" {
  description = "Name of the Cloud Operations Dashboard project"
  type        = string
  default     = "cloudops"
}

variable "container_image" {
  description = "Docker image URI stored in Amazon ECR"
  type        = string
  default     = "594559484710.dkr.ecr.ap-southeast-2.amazonaws.com/cloud-operations-dashboard:v1"
}

variable "vpc_id" {
  description = "VPC ID used by the ECS service"
  type        = string
  default     = "vpc-0e544ef52c7b9c352"
}

variable "subnet_ids" {
  description = "Subnet IDs used by the ECS service"
  type        = list(string)
  default = [
    "subnet-05f34da1fc10b394d",
    "subnet-0ca2ea20c977c98fa",
    "subnet-0cc0939ec7a03b1ed"
  ]
}

variable "allowed_ip" {
  description = "IP address allowed to access the dashboard"
  type        = string
  default     = "103.147.160.2/32"
}