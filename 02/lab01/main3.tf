/*
    Public Subnet < NAT Gateway
    Private Subnet
    Routing Table
    Security Group
    EC2
*/

resource "aws_eip" "myEIP" {
  domain = "vpc"

  tags = {
    Name = "myEIP"
  }
}

resource "aws_nat_gateway" "myPrivateNAT" {
  allocation_id = aws_eip.myEIP.id
  subnet_id     = aws_subnet.myPubSN.id

  tags = {
    Name = "myNAT-GW"
  }

  depends_on = [aws_internet_gateway.myIGW]
}

resource "aws_subnet" "myPriSN" {
  vpc_id     = aws_vpc.myVPC.id
  cidr_block = "10.0.2.0/24"

  tags = {
    Name = "myPriSN"
  }
}

resource "aws_route_table" "myPriRT" {
  vpc_id = aws_vpc.myVPC.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_nat_gateway.myPrivateNAT.id
  }

  tags = {
    Name = "myPriRT"
  }
}

resource "aws_route_table_association" "myPriRTAssoc" {
  subnet_id      = aws_subnet.myPriSN.id
  route_table_id = aws_route_table.myPriRT.id
}

resource "aws_security_group" "myPriSG" {
  name        = "myPriSG"
  description = "Allow 22,80 inbound"
  vpc_id      = aws_vpc.myVPC.id

  tags = {
    Name = "myPriSG"
  }
}

resource "aws_vpc_security_group_ingress_rule" "allowPri_22" {
  security_group_id = aws_security_group.myPriSG.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 22
  ip_protocol       = "tcp"
  to_port           = 22
}

resource "aws_vpc_security_group_ingress_rule" "allowPri_80" {
  security_group_id = aws_security_group.myPriSG.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  ip_protocol       = "tcp"
  to_port           = 80
}

resource "aws_vpc_security_group_egress_rule" "allowPri_all" {
  security_group_id = aws_security_group.myPriSG.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1" # semantically equivalent to all ports
}

resource "aws_instance" "myPriEC2" {
  ami                    = data.aws_ami.myAMI.id
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.myPriSN.id
  vpc_security_group_ids = [aws_security_group.myPriSG.id]
  key_name               = "mykeypair2"

  user_data_replace_on_change = true
  user_data                   = <<-EOF
    #!/bin/bash
    dnf install -y httpd
    echo "my WEB" > /var/www/html/index.html
    systemctl start httpd
    EOF

  tags = {
    Name = "myPriEC2"
  }

  depends_on = [aws_key_pair.mykeypair2]
}