resource "aws_lb" "alb" {
  name               = var.alb_name
  internal           = false
  load_balancer_type = "application"

  security_groups = [aws_security_group.alb_sg.id]

  subnets = [
    aws_subnet.public_1.id,
    aws_subnet.public_2.id
  ]

  tags = merge(
    var.common_tags,
    {
      Name = var.alb_name
    }
  )
}

resource "aws_lb_target_group" "tg" {
  name     = var.target_group_name
  port     = var.alb_target_port
  protocol = "HTTP"

  vpc_id = aws_vpc.main.id

  health_check {
    path = var.health_check_path
  }

  tags = merge(
    var.common_tags,
    {
      Name = var.target_group_name
    }
  )
}

resource "aws_lb_listener" "listener" {
  load_balancer_arn = aws_lb.alb.arn

  port     = 80
  protocol = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.tg.arn
  }
}