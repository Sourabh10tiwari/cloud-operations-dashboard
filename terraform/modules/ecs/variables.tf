variable "aws_region" {
  description = "AWS region for ECS resources"
  type        = string
}

variable "container_image" {
  description = "Docker image URI stored in ECR"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID for the ECS security group"
  type        = string
}

variable "subnet_ids" {
  description = "Subnet IDs for the ECS service"
  type        = list(string)
}

variable "allowed_ip" {
  description = "IP address allowed to access the dashboard"
  type        = string
}

variable "execution_role_arn" {
  description = "ECS task execution role ARN"
  type        = string
}

variable "task_role_arn" {
  description = "ECS task role ARN"
  type        = string
}