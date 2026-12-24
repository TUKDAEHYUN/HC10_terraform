# Provider 설정
provider "aws" {
  region = "us-east-2"
}

# EC2 인스턴스 AMI ID를 위한 Data Source 조회
# * Amazon Linux 2023 AMI
data "aws_ami" "amazonLinux" {
  most_recent = true

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-kernel-6.*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  owners = ["137112412989"]
}

# Security Group 생성
resource "aws_security_group" "mySG" {
  name        = "mySG"
  description = "allow 22/tcp ingress"

  tags = {
    Name = "mySG"
  }
}

resource "aws_vpc_security_group_ingress_rule" "mySG_22" {
  security_group_id = aws_security_group.mySG.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
}

resource "aws_vpc_security_group_egress_rule" "mySG_egress" {
  security_group_id = aws_security_group.mySG.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1" # semantically equivalent to all ports
}

# EC2 생성
resource "aws_instance" "myInstance" {
  ami             = data.aws_ami.amazonLinux.id
  instance_type   = "t3.micro"
  security_groups = ["mySG"]
  key_name        = "mykeypair"

  tags = {
    Name = "myInstance"
  }
}

output "ami_id" {
  value       = aws_instance.myInstance.ami
  description = "Amazone Linux 2023 AMI ID"
}

output "myEC2PublicIP" {
  value = aws_instance.myInstance.public_ip
}