resource "aws_ecs_task_definition" "dashboard" {
  family                   = "cloudops-dashboard-task"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"

  cpu    = "256"
  memory = "512"

  execution_role_arn = aws_iam_role.ecs_execution_role.arn
  task_role_arn      = aws_iam_role.ecs_task_role.arn

  runtime_platform {
    operating_system_family = "LINUX"
    cpu_architecture        = "X86_64"
  }

  container_definitions = jsonencode([
    {
      name      = "cloudops-dashboard"
      image     = "594559484710.dkr.ecr.ap-southeast-2.amazonaws.com/cloud-operations-dashboard:v1"
      cpu       = 0
      essential = true

      portMappings = [
        {
          containerPort = 5000
          hostPort      = 5000
          protocol      = "tcp"
          name          = "cloudops-dashboard-5000-tcp"
          appProtocol   = "http"
        }
      ]

      environment      = []
      environmentFiles = []
      mountPoints      = []
      volumesFrom      = []
      ulimits          = []
      systemControls   = []

      logConfiguration = {
        logDriver = "awslogs"

        options = {
          "awslogs-group"         = "/ecs/cloudops-dashboard"
          "awslogs-create-group"  = "true"
          "awslogs-region"        = "ap-southeast-2"
          "awslogs-stream-prefix" = "ecs"
        }

        secretOptions = []
      }
    }
  ])
}