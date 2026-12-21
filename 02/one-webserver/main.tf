/*
  ONE Web Server Configuration
  1) Security Group
  https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/security_group
  2) EC2 
  * Ubuntu 26.04 LTS
  * user_data
*/



# Security Group
resource "aws_security_group" "my_sg" {
  name        = "my_sg"
  description = "Allow 8080/tcp inbound traffic and all outbound traffic"

  tags = {
    Name = "my_sg"
  }
}

resource "aws_vpc_security_group_ingress_rule" "allow_8080" {
  security_group_id = aws_security_group.my_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  ip_protocol       = "tcp"
  to_port           = 80
}

resource "aws_vpc_security_group_ingress_rule" "allow_ssh" {
  security_group_id = aws_security_group.my_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 22
  ip_protocol       = "tcp"
  to_port           = 22
}

resource "aws_vpc_security_group_egress_rule" "allow_all" {
  security_group_id = aws_security_group.my_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1" # semantically equivalent to all ports
}



# EC2
resource "aws_instance" "myinstance" {
  ami                    = "ami-03a112ae6a20795ec"
  instance_type          = "t3.micro"
  vpc_security_group_ids = [aws_security_group.my_sg.id]
  key_name               = "mykeypair"

  user_data_replace_on_change = true
  user_data                   = <<-EOF
    #!/bin/bash
    sudo apt update && sudo apt install -y apache2
    echo 'WEB' > /var/www/html/index.html
    sudo systemctl enable --now httpd
    EOF

  tags = {
    Name = "myinstance"
  }
}
