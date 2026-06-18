data "aws_ami" "amazonlinux" {
  most_recent = true

  owners = [var.ami_owner_id]

  filter {
    name   = "name"
    values = [var.ami_name_pattern]
  }
}

resource "aws_instance" "app" {
  ami           = data.aws_ami.amazonlinux.id
  instance_type = var.ec2_instance_type

  subnet_id = aws_subnet.public_1.id

  key_name = var.ec2_key_name

  vpc_security_group_ids = [
    aws_security_group.ec2_sg.id
  ]

  iam_instance_profile = aws_iam_instance_profile.ec2_profile.name

  user_data = templatefile(
  "${path.module}/templates/userdata.sh.tpl",
  {
    rds_endpoint = aws_db_instance.mysql.address
    db_user      = var.db_username
    db_password  = var.db_password
  }
)

  tags = merge(
    var.common_tags,
    {
      Name = var.ec2_instance_name
    }
  )
}

resource "aws_lb_target_group_attachment" "app" {
  target_group_arn = aws_lb_target_group.tg.arn
  target_id        = aws_instance.app.id
  port             = 80
}