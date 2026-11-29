resource "aws_security_group" "ecs" {
  name        = "cloudops-ecs-sg"
  description = "Security group for Cloud Operations Dashboard"
  vpc_id      = "vpc-0e544ef52c7b9c352"

  ingress {
    from_port   = 5000
    to_port     = 5000
    protocol    = "tcp"
    cidr_blocks = ["103.147.160.2/32"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}