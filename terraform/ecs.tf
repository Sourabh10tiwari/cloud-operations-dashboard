resource "aws_ecs_cluster" "main" {
  name = "cloudops-ecs-cluster"

  configuration {
    execute_command_configuration {
      logging = "DEFAULT"
    }
  }
}