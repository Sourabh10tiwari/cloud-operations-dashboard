resource "aws_ecs_service" "dashboard" {
  name            = "cloudops-dashboard-service"
  cluster         = aws_ecs_cluster.main.id
  task_definition = "${aws_ecs_task_definition.dashboard.family}:${aws_ecs_task_definition.dashboard.revision}"

  desired_count = 1
  launch_type   = "FARGATE"

  platform_version = "LATEST"

  deployment_maximum_percent         = 200
  deployment_minimum_healthy_percent = 100

  deployment_circuit_breaker {
    enable   = true
    rollback = true
  }

  network_configuration {
    subnets = [
      "subnet-05f34da1fc10b394d",
      "subnet-0ca2ea20c977c98fa",
      "subnet-0cc0939ec7a03b1ed"
    ]

    security_groups = [
      aws_security_group.ecs.id
    ]

    assign_public_ip = true
  }

  enable_ecs_managed_tags = true
  enable_execute_command = false

  propagate_tags = "NONE"

  availability_zone_rebalancing = "ENABLED"
}