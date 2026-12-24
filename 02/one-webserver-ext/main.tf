provider "aws" {
  region = "us-east-2"
}

resource "aws_security_group" "allow_80" {
  # [수정전]
  #  name        = "allow_80"
  # [수정후]
  name        = var.security_group_name
  description = "Allow TLS inbound traffic and all outbound traffic"

  tags = {
    Name = "my_${var.security_group_name}"
  }
}

resource "aws_vpc_security_group_ingress_rule" "allow_80_http" {
  security_group_id = aws_security_group.allow_80.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = var.web_port
  to_port           = var.web_port
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "allow_all_traffic_ipv4" {
  security_group_id = aws_security_group.allow_80.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

resource "aws_instance" "myinstance" {
  ami                    = "ami-0f5fcdfbd140e4ab7"
  instance_type          = "t3.micro"
  vpc_security_group_ids = [aws_security_group.allow_80.id]

  user_data_replace_on_change = true
  user_data                   = <<-EOF
    #!/bin/bash
    apt update && apt install -y apache2
    echo "My Ubuntu Web" > /var/www/html/index.html
    systemctl start apache2
    EOF

  tags = {
    Name = "My-First-Instance"
  }
}
