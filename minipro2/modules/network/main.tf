# VPC 생성

resource "aws_vpc" "myVPC" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true

  tags = {
    Name = "myVPC"
  }
}

# IGW 생성 및 연결

resource "aws_internet_gateway" "myIGW" {
  vpc_id = aws_vpc.myVPC.id

  tags = {
    Name = "myIGW"
  }
}

# Public Subnet 생성

data "aws_availability_zones" "available" {
    state = "available"
}

resource "aws_subnet" "myPubSN1" {
  vpc_id                  = aws_vpc.myVPC.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true
  availability_zone       = data.aws_availability_zones.available.names[0]

  tags = {
    Name = "myPubSN1"
  }
}

resource "aws_subnet" "myPubSN2" {
  vpc_id                  = aws_vpc.myVPC.id
  cidr_block              = "10.0.3.0/24"
  map_public_ip_on_launch = true
  availability_zone       = data.aws_availability_zones.available.names[1]

  tags = {
    Name = "myPubSN2"
  }
}

# Private Subnet 생성

resource "aws_subnet" "myPriSN1" {
  vpc_id            = aws_vpc.myVPC.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = data.aws_availability_zones.available.names[0]

  tags = {
    Name = "myPriSN1"
  }
}

resource "aws_subnet" "myPriSN2" {
  vpc_id            = aws_vpc.myVPC.id
  cidr_block        = "10.0.4.0/24"
  availability_zone = data.aws_availability_zones.available.names[1]

  tags = {
    Name = "myPriSN2"
  }
}

# NAT 설정
resource "aws_eip" "myNATEIP" {
  domain = "vpc"
}

resource "aws_nat_gateway" "myNAT" {
  allocation_id = aws_eip.myNATEIP.id
  subnet_id     = aws_subnet.myPubSN1.id

  depends_on = [
    aws_internet_gateway.myIGW
  ]

  tags = {
    Name = "myNAT"
  }
}

# Routing Table 생성 및 서브넷, IGW 연결

resource "aws_route_table" "myPubRT1" {
  vpc_id = aws_vpc.myVPC.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.myIGW.id
  }

  route {
    cidr_block = "10.0.0.0/16"
    gateway_id = "local"
  }

  tags = {
    Name = "myPubRT1"
  }
}

resource "aws_route_table" "myPubRT2" {
  vpc_id = aws_vpc.myVPC.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.myIGW.id
  }

  route {
    cidr_block = "10.0.0.0/16"
    gateway_id = "local"
  }

  tags = {
    Name = "myPubRT2"
  }
}

resource "aws_route_table" "myPriRT1" {
  vpc_id = aws_vpc.myVPC.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_nat_gateway.myNAT.id
  }

  route {
    cidr_block = "10.0.0.0/16"
    gateway_id = "local"
  }

  tags = {
    Name = "myPriRT1"
  }
}

resource "aws_route_table" "myPriRT2" {
  vpc_id = aws_vpc.myVPC.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_nat_gateway.myNAT.id
  }
  
  route {
    cidr_block = "10.0.0.0/16"
    gateway_id = "local"
  }

  tags = {
    Name = "myPriRT2"
  }
}

resource "aws_route_table_association" "myPubRT1as" {
  subnet_id      = aws_subnet.myPubSN1.id
  route_table_id = aws_route_table.myPubRT1.id
}

resource "aws_route_table_association" "myPubRT2as" {
  subnet_id      = aws_subnet.myPubSN2.id
  route_table_id = aws_route_table.myPubRT2.id
}

resource "aws_route_table_association" "myPriRT1as" {
  subnet_id      = aws_subnet.myPriSN1.id
  route_table_id = aws_route_table.myPriRT1.id
}

resource "aws_route_table_association" "myPriRT2as" {
  subnet_id      = aws_subnet.myPriSN2.id
  route_table_id = aws_route_table.myPriRT2.id
}