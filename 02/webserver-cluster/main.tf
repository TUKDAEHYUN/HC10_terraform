# 0. Basic Infra
# -
# 1. TG + ALB
# TG
# ALB
# 2. LT + ASG
# LT
# ASG



# 0. Basic Infra
# Default VPC
# Default Subnet(Public Subnet)

# https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/vpc

# Default VPC
data "aws_vpc" "default" {
  default = true
}

# Default Subnets
data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

# 1. TG + ALB

# 1) TG
# - SG
# https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/security_group

resource "aws_security_group" "mySG_TG" {
  name        = "mySG_TG"
  description = "SG for TG"
  vpc_id      = data.aws_vpc.default.id

  tags = var.mySG_TG_tag
}

resource "aws_vpc_security_group_ingress_rule" "mySG_allow_80" {
  security_group_id = aws_security_group.mySG_TG.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = var.http_port
  to_port           = var.http_port

  tags = var.mySG_TG_80_tag
}

resource "aws_vpc_security_group_egress_rule" "mySG_allow_egress" {
  security_group_id = aws_security_group.mySG_TG.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1" # semantically equivalent to all ports

  tags = var.mySG_TG_All_tag
}

# - TG
# 

resource "aws_lb_target_group" "myALB-TG" {
  name     = "myALB-TG"
  port     = 80
  protocol = "HTTP"
  vpc_id   = data.aws_vpc.default.id
}


# 2) ALB

# Application LoadBalancer
#

resource "aws_lb" "myALB" {
  name               = "myALB"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.mySG_TG.id]
  subnets            = data.aws_subnets.default.ids
}

# LoadBalancer Listener

resource "aws_lb_listener" "myALB_listener" {
  load_balancer_arn = aws_lb.myALB.arn
  port              = "${var.http_port}"
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.myALB-TG.arn
  }
}

# Security Group
# 기존 그룹 mySG-TG

# AMI: Amazon 2023 AMI
# https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/instance

data "aws_ami" "amazonAMI2023" {
  most_recent = true

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  owners = ["137112412989"]
}


# Launch Template
# https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/launch_template

resource "aws_launch_template" "myLT" {
  name          = "myLT"
  image_id      = data.aws_ami.amazonAMI2023.id
  instance_type = var.myLT_instance_type
  key_name      = "mykeypair"

  vpc_security_group_ids = [
    aws_security_group.mySG_TG.id
  ]

  user_data = filebase64("./user_data.sh")
}

# Auto Scaling Group
# https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/autoscaling_group
# * target_group_arns
# * depends_on

resource "aws_autoscaling_group" "myASG" {
  name              = "myASG"
  max_size          = var.myASG_min
  min_size          = var.myASG_max
  health_check_type = "ELB"
  vpc_zone_identifier = data.aws_subnets.default.ids

  target_group_arns = [aws_lb_target_group.myALB-TG.arn]
  depends_on        = [aws_lb_target_group.myALB-TG]

  launch_template {
    id      = aws_launch_template.myLT.id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = "myASG"
    propagate_at_launch = true
  }
}
