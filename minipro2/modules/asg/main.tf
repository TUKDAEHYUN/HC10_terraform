# ALB 
# * Security Group 생성
resource "aws_security_group" "myLBSG" {
  name        = "myLBSG"
  description = "Allow 80 inbound traffic and all outbound traffic"
  vpc_id      = var.vpc_id

  tags = {
    Name = "myLBSG"
  }
}

resource "aws_vpc_security_group_ingress_rule" "myLBSG_80_in" {
  security_group_id = aws_security_group.myLBSG.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port = 80
  to_port = 80
}

resource "aws_vpc_security_group_egress_rule" "myLBSG_all_out" {
  security_group_id = aws_security_group.myLBSG.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

# LB
resource "aws_lb" "myALB" {
  name               = "myALB"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.myLBSG.id]
  subnets            = var.pub_subnet_ids

  tags = {
    Environment = "myALB"
  }
}

# * LB TG
resource "aws_lb_target_group" "myALB-TG" {
  name        = "myALB-TG"
  target_type = "instance"
  port        = 80
  protocol    = "HTTP"
  vpc_id      = var.vpc_id

  tags = {
    Name = "myALB-TG"
  }
}

# * LB Listener
resource "aws_lb_listener" "myALBListener" {
  load_balancer_arn = aws_lb.myALB.arn

  port     = 80
  protocol = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.myALB-TG.arn
  }
}

# Template
# * Security Group 생성
resource "aws_security_group" "myWebSG" {
  name        = "myWebSG"
  description = "Allow 80 inbound traffic and all outbound traffic"
  vpc_id      = var.vpc_id

  tags = {
    Name = "myWebSG"
  }
}

resource "aws_vpc_security_group_ingress_rule" "myWebSG_80_in" {
  security_group_id = aws_security_group.myWebSG.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port = 80
  to_port = 80
}

resource "aws_vpc_security_group_egress_rule" "myWebSG_all_out" {
  security_group_id = aws_security_group.myWebSG.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

# * AMI
data "aws_ami" "myAMI" {
  most_recent = true

  filter {
    name   = "name"
    values = ["al2023-ami-2023.12.*-kernel-*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  owners = ["137112412989"]
}

# * Key Pair 생성
resource "aws_key_pair" "mynewkey" {
  key_name   = "mynewkey"
  public_key = file("~/.ssh/mynewkey.pub")
}

# * Template 생성
resource "aws_launch_template" "myASGTemplate" {
  name = "myASGTemplate"

  image_id = data.aws_ami.myAMI.id
  instance_type = "t3.micro"
  key_name = aws_key_pair.mynewkey.key_name

  vpc_security_group_ids = [aws_security_group.myWebSG.id]

  tag_specifications {
    resource_type = "instance"

    tags = {
      Name = "myDevEC2"
    }
  }

  user_data = base64encode(templatefile(
    "${path.module}/user_data.sh",
    {
      db_host     = var.db_endpoint
      db_name     = "mydb"
      db_user     = "admin"
      db_password = var.db_password
    }
  ))
}

# ASG

resource "aws_autoscaling_group" "myASG" {
  max_size           = 2
  min_size           = 2

  vpc_zone_identifier = var.pri_subnet_ids

  launch_template {
    id      = aws_launch_template.myASGTemplate.id
    version = aws_launch_template.myASGTemplate.latest_version
  }
}

resource "aws_autoscaling_attachment" "myASGasTG" {
  autoscaling_group_name = aws_autoscaling_group.myASG.id
  lb_target_group_arn    = aws_lb_target_group.myALB-TG.arn
}
