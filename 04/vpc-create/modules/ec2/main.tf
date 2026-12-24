# SG 생성
resource "aws_security_group" "mySG" {
  name        = "mySG"
  description = "Allow 22, 80 inbound traffic and all outbound traffic"
  vpc_id      = var.vpc_id

  tags = var.ec2_tag
}

resource "aws_vpc_security_group_ingress_rule" "mySG_allow_80" {
  security_group_id = aws_security_group.mySG.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
}

resource "aws_vpc_security_group_ingress_rule" "mySG_allow_22" {
  security_group_id = aws_security_group.mySG.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
}

resource "aws_vpc_security_group_egress_rule" "allow_all_traffic_ipv4" {
  security_group_id = aws_security_group.mySG.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

# AMI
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

# EC2 생성
resource "aws_instance" "myEC2" {
  ami           = data.aws_ami.myAMI.id
  instance_type = "t3.micro"
  subnet_id = var.subnet_id
  vpc_security_group_ids = [aws_security_group.mySG.id]
  key_name = "mykeypair"
  # user_data = file("../modules/ec2/user_data.sh")
  user_data = file("${path.module}/user_data.sh")
  tags = var.myec2_tag
}

# Keyname
# user_Data